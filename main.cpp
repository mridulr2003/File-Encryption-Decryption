#include <iostream>
#include <string>
#include <vector>
#include <windows.h>
#include <fstream>
#include "./src/app/processes/ProcessManagement.hpp"
#include "./src/app/processes/Task.hpp"

// Helper function to check if a path exists
bool pathExists(const std::string& path) {
    DWORD attributes = GetFileAttributesA(path.c_str());
    return (attributes != INVALID_FILE_ATTRIBUTES);
}

// Helper function to check if a path is a directory
bool isDirectory(const std::string& path) {
    DWORD attributes = GetFileAttributesA(path.c_str());
    return (attributes != INVALID_FILE_ATTRIBUTES) && (attributes & FILE_ATTRIBUTE_DIRECTORY);
}

// Helper function to recursively find all files in a directory
void findFilesRecursively(const std::string& directory, std::vector<std::string>& files) {
    WIN32_FIND_DATAA findFileData;
    std::string searchPath = directory + "\\*";
    HANDLE hFind = FindFirstFileA(searchPath.c_str(), &findFileData);
    
    if (hFind == INVALID_HANDLE_VALUE) {
        return;
    }
    
    do {
        std::string fileName = findFileData.cFileName;
        if (fileName != "." && fileName != "..") {
            std::string fullPath = directory + "\\" + fileName;
            
            if (findFileData.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) {
                // Recursively search subdirectories
                findFilesRecursively(fullPath, files);
            } else {
                // It's a regular file
                files.push_back(fullPath);
            }
        }
    } while (FindNextFileA(hFind, &findFileData) != 0);
    
    FindClose(hFind);
}

int main(int argc, char* argv[]) {
    std::string directory;
    std::string action;

    std::cout << "Enter the directory path: ";
    std::getline(std::cin, directory);

    std::cout << "Enter the action (encrypt/decrypt): ";
    std::getline(std::cin, action);

    try {
        if (pathExists(directory) && isDirectory(directory)) {
            ProcessManagement processManagement;
            std::vector<std::string> files;
            
            // Find all files recursively
            findFilesRecursively(directory, files);

            for (const std::string& filePath : files) {
                IO io(filePath);
                std::fstream f_stream = std::move(io.getFileStream());

                if (f_stream.is_open()) {
                    Action taskAction = (action == "encrypt") ? Action::ENCRYPT : Action::DECRYPT;
                    auto task = std::make_unique<Task>(std::move(f_stream), taskAction, filePath);
                    processManagement.submitToQueue(std::move(task));
                } else {
                    std::cout << "Unable to open file: " << filePath << std::endl;
                }
            }

            processManagement.executeTasks();
        } else {
            std::cout << "Invalid directory path!" << std::endl;
        }
    } catch (const std::exception& ex) {
        std::cout << "Error: " << ex.what() << std::endl;
    }

    return 0;
}