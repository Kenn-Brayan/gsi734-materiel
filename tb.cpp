// ===== tb.cpp : plateforme materielle (pilote top via XSI) =====

// --- 0. Les includes ---
#include <iostream>
#include <fstream>
#include <cstring>
#include <cstdint>
#include "xsi_loader.h"

// Variable globale de comptage des cycles d'horloge
static unsigned long long cycles = 0;

// --- 1. Fonctions utilitaires ---
void tick(Xsi::Loader& loader, int p_clk) {
    s_xsi_vlog_logicval val_1 = {1, 0};
    s_xsi_vlog_logicval val_0 = {0, 0};

    loader.put_value(p_clk, &val_1);
    loader.run(5);
    loader.put_value(p_clk, &val_0);
    loader.run(5);
    cycles++;
}

void ecrire(Xsi::Loader& loader, int port, uint32_t valeur) {
    s_xsi_vlog_logicval v;
    v.aVal = valeur;
    v.bVal = 0;
    loader.put_value(port, &v);
}

uint32_t lire(Xsi::Loader& loader, int port) {
    s_xsi_vlog_logicval v;
    loader.get_value(port, &v);
    return v.aVal;
}

int main() {
    // --- 2. Ouvrir le design ---
    std::string sim_lib = "xsim.dir/top/xsimk.so";
    std::string xil_lib = "libxv_simulator_kernel.so";
    Xsi::Loader loader(sim_lib, xil_lib);

    s_xsi_setup_info info;
    memset(&info, 0, sizeof(info));
    info.logFileName = nullptr;
    char wdb_name[] = "xsim.wdb";
    info.wdbFileName = wdb_name;
    loader.open(&info);

    // --- 3. Trouver les 8 ports ---
    int p_clk      = loader.get_port_number("clk");
    int p_rst_n    = loader.get_port_number("rst_n");
    int p_s_tdata  = loader.get_port_number("s_tdata");
    int p_s_tvalid = loader.get_port_number("s_tvalid");
    int p_s_tready = loader.get_port_number("s_tready");
    int p_m_tdata  = loader.get_port_number("m_tdata");
    int p_m_tvalid = loader.get_port_number("m_tvalid");
    int p_m_tready = loader.get_port_number("m_tready");

    // --- 4. Lire l'image (64x64) ---
    std::ifstream fichier("image.txt");
    if (!fichier.is_open()) {
        std::cerr << "Erreur : impossible d'ouvrir image.txt" << std::endl;
        loader.close();
        return 1;
    }

    int largeur = 0;
    int hauteur = 0;
    if (!(fichier >> largeur >> hauteur) || largeur != 64 || hauteur != 64) {
        std::cerr << "Erreur : dimensions attendues 64x64 dans image.txt" << std::endl;
        loader.close();
        return 1;
    }

    int image[64][64];
    for (int r = 0; r < hauteur; ++r) {
        for (int c = 0; c < largeur; ++c) {
            if (!(fichier >> image[r][c])) {
                std::cerr << "Erreur : lecture incomplete a (" << r << ", " << c << ")" << std::endl;
                loader.close();
                return 1;
            }
        }
    }
    fichier.close();

    // --- 5. Reset ---
    ecrire(loader, p_rst_n,    0);
    ecrire(loader, p_m_tready, 0);
    ecrire(loader, p_s_tvalid, 0);
    ecrire(loader, p_s_tdata,  0);
    for (int k = 0; k < 2; ++k) {
        tick(loader, p_clk);
    }

    ecrire(loader, p_m_tready, 1);
    for (int k = 0; k < 3; ++k) {
        tick(loader, p_clk);
    }

    ecrire(loader, p_rst_n, 1);
    for (int k = 0; k < 5; ++k) {
        tick(loader, p_clk);
    }

    // --- 6. Boucle sur les 62x62 fenetres ---
    cycles = 0;
    int resultat[62][62];

    for (int r = 0; r < 62; ++r) {
        for (int c = 0; c < 62; ++c) {
            // Envoyer les 9 pixels de la fenetre 3x3 ancree en (r, c)
            for (int i = 0; i < 3; ++i) {
                for (int j = 0; j < 3; ++j) {
                    while (lire(loader, p_s_tready) == 0) {
                        tick(loader, p_clk);
                    }
                    ecrire(loader, p_s_tdata,  static_cast<uint32_t>(image[r + i][c + j]));
                    ecrire(loader, p_s_tvalid, 1);
                    tick(loader, p_clk);
                }
            }

            // Fin de la fenetre de 9 pixels : repasser s_tvalid a 0
            ecrire(loader, p_s_tvalid, 0);
            ecrire(loader, p_s_tdata,  0);

            // Attendre que m_tvalid passe a 1 (avec m_tready deja a 1)
            while (lire(loader, p_m_tvalid) == 0) {
                tick(loader, p_clk);
            }
            resultat[r][c] = static_cast<int>(lire(loader, p_m_tdata));
            tick(loader, p_clk);
        }
    }

    // --- 7. Ecrire resultat.txt ---
    std::ofstream sortie("resultat.txt");
    if (!sortie.is_open()) {
        std::cerr << "Erreur : impossible de creer resultat.txt" << std::endl;
        loader.close();
        return 1;
    }

    sortie << "62 62\n";
    for (int r = 0; r < 62; ++r) {
        for (int c = 0; c < 62; ++c) {
            sortie << resultat[r][c];
            if (c < 61) {
                sortie << " ";
            }
        }
        sortie << "\n";
    }
    sortie.close();

    // --- 8. Afficher les cycles et le temps ---
    double temps_sec = static_cast<double>(cycles) / 300000000.0;
    std::cout << "Cycles total : " << cycles << std::endl;
    std::cout << "Temps estime (@300 MHz) : " << temps_sec << " s ("
              << (temps_sec * 1e6) << " us)" << std::endl;

    // --- 9. Fermer ---
    loader.close();
    return 0;
}
