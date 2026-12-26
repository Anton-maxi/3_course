#include <iostream>
#include <vector>
#include <random>
#include <cstdlib>
#include <string>
#include <algorithm>
#include <iomanip>
using namespace std;

// Імітує стрільбу одного стрільця, повертає його постріли (1 влучив, 0 промах)
vector<int> shoot(double p, int n, mt19937 &gen)
{
    uniform_real_distribution<double> dist(0.0, 1.0);
    vector<int> shots;
    for (int i = 0; i < n; i++)
    {
        // Імітація пострілу: випадкове число від 0 до 1
        double r = dist(gen);
        // Влучення, якщо число не більше за p, тоді стрільба припиняється
        if (r <= p)
        {
            shots.push_back(1);
            break;
        }
        else
        {
            shots.push_back(0);
        }
    }

    return shots;
}

// Постріли одного стрільця текстом, наприклад "001 (3)"
string shotsText(const vector<int> &shots)
{
    string text;
    for (int x : shots)
        text += to_string(x);
    return text + " (" + to_string(shots.size()) + ")";
}

// Шапка таблиці, width - ширина стовпця одного стрільця
void printHeader(int width)
{
    string gap(width - 10, ' ');
    cout << "    №   Стрілець 1" << gap << "Стрілець 2" << gap << "Стрілець 3" << gap << "A  B  C" << endl;
    cout << string(15 + 3 * width, '-') << endl;
}

// Один рядок таблиці, тобто один дослід
void printRow(int i, const vector<int> &s1, const vector<int> &s2,
              const vector<int> &s3, bool a, bool b, bool c, int width)
{
    cout << right << setw(5) << i << "   " << left
         << setw(width) << shotsText(s1)
         << setw(width) << shotsText(s2)
         << setw(width) << shotsText(s3)
         << a << "  " << b << "  " << c << endl;
}

int main()
{
    system("chcp 65001 > nul"); // українські літери в консолі
    mt19937 gen(random_device{}());

    // Введення боєзапасу, повторюється, поки не введено ціле число від 1
    int n;
    cout << "Кількість патронів у кожного стрільця n = ";
    while (!(cin >> n) || n < 1)
    {
        cin.clear();
        cin.ignore(10000, '\n');
        cout << "Введіть ціле число від 1: ";
    }

    const int N = 1000;
    int countA = 0, countB = 0, countC = 0;
    int width = max(14, n + 6); // щоб стовпці були рівні за будь-якого n
    printHeader(width);
    for (int i = 1; i <= N; i++)
    {
        // Імітація стрільби трьох стрільців, k - кількість витрачених патронів
        vector<int> s1 = shoot(0.5, n, gen);
        int k1 = s1.size();
        vector<int> s2 = shoot(0.3, n, gen);
        int k2 = s2.size();
        vector<int> s3 = shoot(0.2, n, gen);
        int k3 = s3.size();
        bool a, b, c;
        // Подія A: у всіх разом лишився хоча б один патрон
        a = k1 + k2 + k3 < 3 * n;
        // Подія B: ніхто не витратив увесь боєзапас
        b = k1 < n && k2 < n && k3 < n;
        // Подія C: рівно один стрілець витратив увесь боєзапас
        c = ((k1 == n) + (k2 == n) + (k3 == n)) == 1;
        // Виведення десяти перших і десяти останніх дослідів
        if (i <= 10 || i > N - 10)
            printRow(i, s1, s2, s3, a, b, c, width);
        if (i == 10)
            cout << "  ..." << endl;
        // Підрахунок дослідів, у яких сталася подія
        countA += a;
        countB += b;
        countC += c;
    }
    // Імовірність події: кількість її появ поділена на кількість дослідів
    double pA, pB, pC;
    pA = (double)countA / (double)N;
    pB = (double)countB / (double)N;
    pC = (double)countC / (double)N;
    cout << string(15 + 3 * width, '-') << endl;
    cout << "P(A) = " << pA << endl;
    cout << "P(B) = " << pB << endl;
    cout << "P(C) = " << pC << endl;
    return 0;
}