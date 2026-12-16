#include<iostream>
#include<string>
#include<fstream>
#include <cctype>
#include<map>
#include <cmath>
using namespace std;

struct akkuVariable{
    string type;
    string value;
};

//trim spaces
string trim(string text){
    size_t first = text.find_first_not_of(" \t");
    if(first==string::npos){
        return "";
    }
    size_t last=text.find_last_not_of(" \t");
    return text.substr(first,last-first+1);
}

//check for numaric number
bool isValidNumber(string value){
    if(value.empty()){
        return false;
    }
    bool digitFound=false;
    bool decimalFound=false;
    size_t start=0;
    if(value[0]=='-'){
        start=1;//handling -ve
    }
    for(size_t i=start; i<value.length();i++){
        char ch=value[i];
        if(isdigit(ch)){
            digitFound=true;
        }
        else if(ch=='.' && !decimalFound){
            decimalFound=true;
        }
        else{
            return false;
        }
    }
    return digitFound;
}
int main(int argc, char** argv){
    //here argv[0] means this cli.exe
    //and argv[1] means the program name

    //checking command
    if(argc<2){
        cout<<"dont find filename"<<endl;
        return 1;
    }
    string filename=argv[1];   //txt file's name
    if(filename.size()<5 || filename.substr(filename.size()-5)!=".akku"){
        cout<<"Error: file must have a .akku extension."<<endl;
        return 1;
    }

    ifstream file(filename);
    if(!file.is_open()){
        cout << "Error: Could not open file.\n";
        return 1;
    }

    string line;
    int lineNumber=0;

    bool startFound=false;
    bool endFound=false;

    map<string, akkuVariable> variables;

    while(getline(file, line)){
        lineNumber++;

        //ignoring empty lines
        if(line.empty() || line.find_first_not_of(" \t\r\n")==string::npos){
            continue;
        }

        //checking start
        if(line=="Oeee!"){
            if(startFound || endFound){
                cout<<"Error at line "<<lineNumber<<": Invalid"<<endl;
                return 1;
            }
            startFound=true;
            continue;
        }
        // Checking end
        if(line == "Bieee!"){
            if(!startFound || endFound){
                cout<<"Error at line "<<lineNumber<<": Invalid NOVA_END."<<endl;
                return 1;
            }
            endFound=true;
            continue;
        }

        //code must be inside the structure
        if(!startFound || endFound){
            cout<<"Error at line "<<lineNumber<<": Code outside program structure."<<endl;
            return 1;
        }

        //printing
        if(line.substr(0,3)=="say"&&((line.length()==3||line[3]==' '||line[3]=='"'))){
            string massage=trim(line.substr(3));
            
            //printing messages
            if(massage.length()>=2 && massage.front()=='"' && massage.back()=='"'){
                cout<<massage.substr(1,massage.length()-2)<<endl;
            }
            else if(massage.length()>=2 &&
            ((massage.front()=='"' && massage.back()!='"') ||
             (massage.front()!='"' && massage.back()=='"') )){
                cout<<"Error at line "<<lineNumber<<": Unknown command."<<endl;
                return 1;
            }
            
            //variable name
            else{
                auto it=variables.find(massage);
                if(it==variables.end()){
                    cout<<"Error at line "<<lineNumber
                    <<": Undefined variable '"<<massage<<"'"<<endl;
                    return 1;
                }
                cout<<it->second.value<<endl;
            }
            
        }

        //variables
        else if(line.substr(0,6)=="listen"&&(line.length()==6||line[6]==' ')){

            size_t position= line.find("=");

            if(position==string::npos){
                cout<<"Syntax Error at line "<<lineNumber
                <<": Missing '=' in variable declaration."<<endl;
                return 1;
            }

            string varName=line.substr(6,position-6);
            string varValue=line.substr(position+1);
            varName=trim(varName);
            varValue=trim(varValue);

            if(varName.empty()){
                cout<<"Syntax Error at line "<<lineNumber
                <<": Variable name is missing."<<endl;
                return 1;
            }

            bool validName=true;
            if(!isalpha(varName[0]) && varName[0]!='_'){
                validName=false;
            }
            for(char ch:varName){
                if(!isalnum(ch) && ch!='_'){
                    validName=false;
                    break;
                }
            }
            if(!validName){
                cout<<"Syntax Error at line "<<lineNumber
                <<": Invalid variable name."<<endl;
                return 1;
            }

            //arithmetic
            size_t operatorPosition=string::npos;
            char arithmeticOperator='\0';
            for (size_t i=0;i<varValue.length();i++){
                if (varValue[i]=='+'||varValue[i]=='-'||
                    varValue[i]=='*'||varValue[i]=='/'||
                    varValue[i]=='%'){
                    // ignore negative number
                    if(i==0&&varValue[i]=='-'){
                        continue;
                    }
                    operatorPosition=i;
                    arithmeticOperator=varValue[i];
                    break;
                }
            }
            
            //datatype
            string type;
            string actualValue;

            string leftOperand;
            string rightOperand;

            if(operatorPosition!=string::npos){
                leftOperand=varValue.substr(0,operatorPosition);
                rightOperand=varValue.substr(operatorPosition+1);
                leftOperand=trim(leftOperand);
                rightOperand=trim(rightOperand);

                if(leftOperand.empty() || rightOperand.empty()){
                    cout<<"Syntax Error at line "<<lineNumber
                    <<": Missing arithmetic operand."<<endl;
                    return 1;
                }
            
                //fixing a+12 type lines
                string leftValue;
                string rightValue;
                
                auto leftIt=variables.find(leftOperand);
                if(leftIt!=variables.end()){
                    leftValue=leftIt->second.value;
                }
                else{
                    leftValue=leftOperand;
                }
                auto rightIt=variables.find(rightOperand);
                if(rightIt!=variables.end()){
                    rightValue=rightIt->second.value;
                }
                else{
                    rightValue=rightOperand;
                }


                if((leftIt!=variables.end() && leftIt->second.type!="int") || 
                   (rightIt!=variables.end() && rightIt->second.type!="int")){
                    cout<<"Error at line "<<lineNumber
                    <<": Cannot perform arithmetic on string variables."<<endl;
                    return 1;
                }

                if(!isValidNumber(leftValue) || !isValidNumber(rightValue)){
                    cout<<"Error at line "<<lineNumber
                    <<": Arithmetic operands must be numeric."<<endl;
                    return 1;
                }

                double leftNumber=stod(leftValue);
                double rightNumber=stod(rightValue);
                double result=0;

                switch(arithmeticOperator){
                    case '+':
                        result=leftNumber+rightNumber;
                        break;
                    case '-':
                        result=leftNumber-rightNumber;
                        break;
                    case '*':
                        result=leftNumber*rightNumber;
                        break;
                    case '/':
                        if(rightNumber==0){
                            cout<<"Runtime Error at line "<<lineNumber
                            <<": Division by zero."<<endl;
                            return 1;
                        }
                        result=leftNumber/rightNumber;
                        break;
                    case '%':
                        if(rightNumber==0){
                            cout<<"Runtime Error at line "<<lineNumber
                            <<": Modulus by zero."<<endl;
                            return 1;
                        }
                        result=fmod(leftNumber,rightNumber);
                        break;
                }
                type = "int";
                actualValue = to_string(result);
            }
            else if(varValue.length()>=2 && varValue.front()=='"' && varValue.back()=='"'){
                type="string";
                actualValue=varValue.substr(1,varValue.length()-2);//removeing ""
            }
            else{
                bool validNumber=true;
                bool decimalFound=false;
                bool digitFound=false;

                size_t start=0;
                //allow a - at the beginning
                if(!varValue.empty() && varValue[0]=='-'){
                    start=1;
                }
                for(size_t i=start;i<varValue.length();i++){
                    char ch=varValue[i];
                    if(isdigit(ch)){
                        digitFound=true;
                    }
                    else if(ch=='.' && !decimalFound){
                        decimalFound=true;
                    }
                    else{
                        validNumber=false;
                        break;
                    }
                }
                if(!validNumber || !digitFound){
                    cout<<"Syntax Error at line "<<lineNumber
                    <<": Invalid value."<<endl;
                    return 1;
                }

                type="int";
                actualValue=varValue;
            }
            
            akkuVariable variable;
            variable.type=type;
            variable.value=actualValue;

            variables[varName]=variable;
        }      
        else {
            cout<<"Error at line "<<lineNumber<<": Unknown command."<<endl;
            return 1;
        }
    }

    if(!startFound){
        cout<<"Error: start missing"<<endl;
        return 1;
    }
    if(!endFound){
        cout<<"Error: end missing"<<endl;
        return 1;
    }
    
    file.close();
    return 0;
}