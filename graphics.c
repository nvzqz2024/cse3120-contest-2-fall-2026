#include "raylib.h"
#include <stdio.h>
#include <time.h>

extern int __stdcall ReadMaps(void);
extern int __stdcall SaveBest(void);
extern void __stdcall ReadBest(void);
extern void __stdcall NewRun(void);
extern void __stdcall TakeTurn(int action, int offset);
extern unsigned char terrain[64];
extern int player, hp, gold, potion, layer, outcome, notice, best;
extern unsigned int seed;

enum { SIDE = 8, TILE = 48, LEFT = 32, TOP = 80 };
typedef enum { TITLE, PLAYING, RESULT } Screen;
static const Color background = {18, 20, 27, 255};
static const Color floorColor = {41, 45, 53, 255};
static const Color ink = {232, 225, 204, 255};
static const char *messages[] = {
    "Find the doorway.", "One gold collected.", "Trap! Lost 20 HP.",
    "Zombie hit! Lost 15 HP.", "A stone wall blocks the way.",
    "Potion stored.", "Pack full. Potion left here.", "Dirt cleared.",
    "Potion used.", "Your pack is empty.", "Already at full health.",
    "Your swing missed.", "Zombie defeated.", "Entered the next layer."
};

static void drawTile(unsigned char tile, int x, int y)
{
    DrawRectangle(x, y, TILE-1, TILE-1, floorColor);
    switch (tile) {
    case '#':
        DrawRectangle(x+1, y+2, 44, 19, DARKGRAY);
        DrawRectangle(x+1, y+24, 21, 20, GRAY);
        DrawRectangle(x+25, y+24, 20, 20, DARKGRAY);
        break;
    case ':':
        DrawRectangle(x+2, y+2, 43, 43, BROWN);
        DrawLine(x+6, y+12, x+21, y+23, DARKBROWN);
        DrawLine(x+21, y+23, x+15, y+36, DARKBROWN);
        break;
    case 'Z':
        DrawRectangle(x+10, y+8, 28, 27, DARKGREEN);
        DrawRectangle(x+13, y+13, 22, 20, LIME);
        DrawRectangle(x+15, y+18, 5, 4, BLACK);
        DrawRectangle(x+26, y+18, 5, 4, BLACK);
        DrawRectangle(x+17, y+33, 15, 8, DARKGREEN);
        break;
    case 'G':
        DrawCircle(x+24, y+24, 11, GOLD);
        DrawCircleLines(x+24, y+24, 8, BROWN);
        break;
    case 'H':
        DrawRectangle(x+20, y+9, 8, 12, LIGHTGRAY);
        DrawCircle(x+24, y+28, 11, MAGENTA);
        DrawRectangle(x+18, y+8, 12, 4, BROWN);
        break;
    case 'T':
        for (int i=0; i<3; ++i) {
            int dx=x+4+i*13;
            DrawTriangle((Vector2){(float)dx, (float)y+33},
                         (Vector2){(float)dx+12, (float)y+33},
                         (Vector2){(float)dx+6, (float)y+16}, RED);
        }
        break;
    case 'D': case 'E':
        DrawRectangle(x+9, y+5, 30, 38, tile=='E' ? GOLD : SKYBLUE);
        DrawRectangle(x+14, y+10, 20, 33, DARKBROWN);
        DrawCircle(x+29, y+28, 2, GOLD);
        break;
    }
}

static void drawHero(Texture2D hero, int x, int y)
{
    if (hero.id) {
        DrawTexturePro(hero, (Rectangle){0,0,(float)hero.width,(float)hero.height},
                       (Rectangle){(float)x+2,(float)y+2,44,44}, (Vector2){0,0}, 0, WHITE);
        return;
    }
    DrawRectangle(x+11, y+8, 26, 31, SKYBLUE);
    DrawRectangle(x+15, y+14, 18, 11, DARKBLUE);
    DrawRectangle(x+18, y+17, 4, 4, WHITE);
    DrawRectangle(x+26, y+17, 4, 4, WHITE);
    DrawRectangle(x+9, y+36, 12, 6, BLUE);
    DrawRectangle(x+27, y+36, 12, 6, BLUE);
}

static void keyboardTurn(void)
{
    static const int keys[] = {KEY_W, KEY_S, KEY_A, KEY_D,
                               KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT};
    static const int offsets[] = {-SIDE, SIDE, -1, 1};
    for (int i=0; i<8; ++i) {
        if (IsKeyPressed(keys[i])) {
            TakeTurn(i >= 4, offsets[i % 4]);
            return;
        }
    }
    if (IsKeyPressed(KEY_E)) TakeTurn(2, 0);
}

static void drawGame(Texture2D hero)
{
    DrawText("TERMINAL TOMB+", LEFT, 26, 32, ink);
    for (int i=0; i<64; ++i)
        drawTile(terrain[i], LEFT+(i%SIDE)*TILE, TOP+(i/SIDE)*TILE);
    drawHero(hero, LEFT+(player%SIDE)*TILE, TOP+(player/SIDE)*TILE);
    DrawText(TextFormat("Layer %d / 3",layer), 448, 80, 24, GOLD);
    DrawText(TextFormat("HP     %d / 100",hp), 448, 130, 20, ink);
    DrawText(TextFormat("Gold   %d",gold), 448, 166, 20, ink);
    DrawText(TextFormat("Potion %d / 1",potion), 448, 202, 20, ink);
    DrawText(TextFormat("Record %d",best), 448, 238, 20, ink);
    DrawText("WASD    Move / dig",448,310,18,SKYBLUE);
    DrawText("Arrows  Attack",448,340,18,SKYBLUE);
    DrawText("E       Drink potion",448,370,18,SKYBLUE);
    DrawText("Q       End run",448,400,18,SKYBLUE);
    DrawText(messages[notice], LEFT, 486, 22, ink);
}

int main(void)
{
    if (!ReadMaps()) {
        fputs("Could not load grids.ini. Launch from the project folder.\n", stderr);
        return 1;
    }
    ReadBest();
    seed=(unsigned int)time(NULL);
    InitWindow(720, 540, "Terminal Tomb+");
    SetTargetFPS(60);
    Texture2D hero={0};
    if (FileExists("hero.png")) hero=LoadTexture("hero.png");
    Screen screen=TITLE;
    int saved=1;
    while (!WindowShouldClose()) {
        if (screen==TITLE || screen==RESULT) {
            if (IsKeyPressed(KEY_Q)) break;
            if (IsKeyPressed(screen==TITLE ? KEY_ENTER : KEY_R)) {
                NewRun();
                screen=PLAYING;
            }
        } else {
            int quit=IsKeyPressed(KEY_Q);
            if (!quit) keyboardTurn();
            if (quit || outcome) {
                saved=SaveBest();
                screen=RESULT;
            }
        }
        BeginDrawing();
        ClearBackground(background);
        if (screen==PLAYING) {
            drawGame(hero);
        } else if (screen==TITLE) {
            drawHero(hero, 48, 92);
            DrawText("TERMINAL TOMB+",48,160,48,ink);
            DrawText("Reach two blue doors, then the golden exit.",48,235,22,GOLD);
            DrawText("Press ENTER to descend",48,330,26,SKYBLUE);
        } else {
            const char *result=outcome==1 ? "You escaped!" :
                               outcome==2 ? "The tomb claimed you." : "Expedition ended.";
            DrawText(result,48,140,42,ink);
            DrawText(TextFormat("Gold %d     Record %d",gold,best),48,228,26,GOLD);
            if (!saved) DrawText("Could not save your record.",48,275,20,RED);
            DrawText("R  Play again      Q  Quit",48,345,24,SKYBLUE);
        }
        EndDrawing();
    }
    int exitCode=0;
    if (screen==PLAYING && !SaveBest()) {
        fputs("Could not save your record.\n", stderr);
        exitCode=1;
    }
    if (hero.id) UnloadTexture(hero);
    CloseWindow();
    return exitCode;
}
