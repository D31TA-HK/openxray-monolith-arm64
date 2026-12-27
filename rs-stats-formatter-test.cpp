#include "RsStatsFormat.hpp"
#include <cassert>
#include <limits>
#include <iostream>
int main() {
 using namespace RsStatsFormat;
 const auto row=Encode(42,123,15.25,std::numeric_limits<double>::quiet_NaN(),[](auto append) {
  append("quote\""); append("line\n"); append("\xc3\xa9"); append("\xff");
 });
 assert(row.find("\"frame\":42")!=std::string::npos);
 assert(row.find("\"fps_smoothed\":null")!=std::string::npos);
 assert(row.find("\\\"")!=std::string::npos);
 assert(row.find("\\u000a")!=std::string::npos);
 assert(row.find("\\u00ff")!=std::string::npos);
 assert(row.find("\xc3\xa9")!=std::string::npos);
 Buffer b;
 for(int i=0;i<305;i++) b.Add(std::to_string(i));
 assert(b.Rows().size()==300 && b.Rows().front()=="5");
 b.Clear(); b.Add(std::string(Buffer::MaxBytes,'a')); b.Add("x");
 assert(b.Rows().size()==1 && b.Rows().front()=="x");
 b.Add(std::string(Buffer::MaxBytes+1,'b'));
 assert(b.Rows().size()==1 && b.Rows().front()=="x");
 std::cout << "9 formatter/buffer assertions passed\n";
}
