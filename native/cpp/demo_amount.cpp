#include <cstdint>
#include <iostream>

// Small non-security-critical utility: format a positive amount in minor units.
// This is not used for authorization, cryptography, or payment execution.
int main(int argc, char** argv) {
    if (argc != 2) {
        std::cerr << "Usage: demo_amount <minor-units>\n";
        return 2;
    }
    try {
        const auto value = std::stoll(argv[1]);
        if (value < 0) return 2;
        std::cout << "INR " << (value / 100) << ".";
        const auto fraction = value % 100;
        if (fraction < 10) std::cout << "0";
        std::cout << fraction << " (demo formatting only)\n";
    } catch (...) {
        std::cerr << "Invalid amount\n";
        return 2;
    }
    return 0;
}
