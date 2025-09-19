#include <iostream>
#include <string>
#include <vector>
#include <filesystem>
#include <fstream>
#include "./src/app/processes/ProcessManagement.hpp"
#include "./src/app/processes/Task.hpp"

// Helper function to check if a path exists
bool pathExists(const std::string& path) {
    return std::filesystem::exists(path);
}

// Helper function to check if a path is a directory
bool isDirectory(const std::string& path) {
    return std::filesystem::is_directory(path);
}

// Helper function to recursively find all files in a directory
void findFilesRecursively(const std::string& directory, std::vector<std::string>& files) {
    try {
        for (const auto& entry : std::filesystem::recursive_directory_iterator(directory)) {
            if (entry.is_regular_file()) {
                files.push_back(entry.path().string());
            }
        }
    } catch (const std::filesystem::filesystem_error& ex) {
        std::cout << "Error accessing directory: " << ex.what() << std::endl;
    }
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