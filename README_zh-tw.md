##ROCKMANX4 BOOST (JP) Ver 2016.08.14 (原 "敵加速‧改 Ver2") 使用說明 
- [PC版CheatEngine Trainer下載](https://goo.gl/QGURGs)
- [PS版PCSX-ReRecording+LuaScript下載](https://goo.gl/WNMZVF) 
- [PS版LuaScript下載](https://goo.gl/f8qz2U) 如果已經有下載過先前版本的可以選這個更新

註：以上版本必須搭配日版遊戲使用。BizHawk版(x4boost.lua)日版、美版皆可使用，遊戲內容相同，請見下方說明。

--------------------------------------

#新增功能：
(1) 進入選關畫面or死亡時會把身上的E罐自動補滿。
(2) 逆襲戰打倒任何一隻頭目後會把HP補滿。

#推薦攻略順序：
(魟魚打不贏可以拿了E就先離開，重點是拿E。)
(孔雀的E如果拿不到可以等靈魂分身/空圓斬之後再來。)

X: 魟魚(E)→火龍→蜘蛛→之後任意
請務必在打卡尼爾之前取得腳部裝備。(無腳部打得贏，但是相當痛苦。)

Zero:魟魚(E)→火龍→孔雀→貓頭鷹→蜘蛛→磨菇→海象→獅子

#已知Bug；
(1) 貓頭鷹關中頭目：如果用究鎧Nova清怪會發現破圖，然後Boss區域的Warning不會結束。

#已修正Bug: 
(1) PC版中孔雀關Area 1的後兩個區域中Game Over/Escape導致遊戲當掉。Ver 20160814已修正，PS版雖然沒這個問題不過同步修改。
(2) 火龍關Area 2火球貼圖錯誤。Ver 20160814已修正。


--------------------------------------

#[PC版]
使用CheatEngine進行記憶體控制。(因為是直接修改遊戲的記憶體，有些防毒軟體會誤認他是病毒。)
對許多敵人有明顯強化，同時對部分關卡有一些改造。
由於許多地方必須要換血甚至分配命數通過，
附上方便的補E機制，沒事多喝E，多喝E沒事。
部分頭目改造過後變得非常困難，請妥善分配關卡順序。

操作方式非常容易，開啟遊戲之後，打開修改器 RMX4BOOST_JP_Ver_20160814.EXE ，(或是安裝Cheat Engine後開啟.CT檔)
按下Ctrl+A，看到BOOST字樣變紅就可以了。

--------------------------------------

#[BizHawk版] (日版/美版)
已在BizHawk 2.11.1 (Nymashock核心)測試。

(1) 下載以下四個檔案，並放在同一個資料夾：
x4boost.lua、boost_logo.lua、boost_logo_jp.lua、boost_logo_us.lua

(2) 在Config->Firmware設定PlayStation BIOS，然後開啟日版Rockman X4或美版Mega Man X4的映像檔。

(3) Tools->Lua Console，開啟x4boost.lua，會自動判斷遊戲版本。
遊戲進行中可以使用Ctrl+A啟動/取消Boost，狀態會顯示在Lua Console。
Boost啟動時，標題畫面與讀取畫面會顯示BOOST標誌。
按Ctrl+L可以啟動/取消關燈模式：地板與牆壁會消失，只留下遠景。預設為關閉，不論Boost是否啟動都可以使用。

--------------------------------------

#[Steam版] (日版/美版)

**下載：** [Releases](https://github.com/Appendko/RockmanX4Boost/releases) (Alpha測試版)

適用於Steam的Mega Man X Legacy Collection (洛克人X 紀念合集)中的X4，已在Cheat Engine 7.7與7.1測試。7.1啟動時會要求系統管理員權限。
敵人、頭目與關卡效果和BizHawk版相同。

(1) 下載X4Boost_Steam.CT，開啟遊戲並選擇X4。

(2) 用Cheat Engine開啟X4Boost_Steam.CT，會自動連接遊戲；如果沒有，請選擇處理程序RXC1.exe。
如果Cheat Engine詢問是否執行CT檔內的Lua script，請選擇「是」。

![CT檔的項目](https://raw.githubusercontent.com/Appendko/RockmanX4Boost/master/images/steam_list_zh.png)

(3) 勾選X4 BOOST，再點回遊戲視窗即可。取消勾選就會關閉Boost。
Boost啟動時，標題畫面與讀取畫面會顯示BOOST標誌。
離開遊戲視窗時遊戲會自動開啟選單，按Tab可以關閉。
在遊戲中按Ctrl+L (或勾選Lights out) 可以啟動/取消關燈模式：地板與牆壁會消失，只留下遠景。預設為關閉，不論Boost是否啟動都可以使用。

(4) 勾選Keyboard mapping就可以使用自己的按鍵，不論Boost是否啟動都可以使用。

![鍵盤設定視窗](https://raw.githubusercontent.com/Appendko/RockmanX4Boost/master/images/steam_keys_zh.png)

按鍵設定會記在你的電腦上。要恢復時，在選單中選擇遊戲預設，或取消勾選即可。
視窗有英文、日文與繁體中文。

--------------------------------------

#[PS版]
使用PCSX-Rerecording(pcsx-rr)的LuaScript功能進行記憶體控制。
對許多敵人有明顯強化，同時對部分關卡有一些改造。
由於許多地方必須要換血甚至分配命數通過，
附上方便的補E機制，沒事多喝E，多喝E沒事。
部分頭目改造過後變得非常困難，請妥善分配關卡順序。

(1) 點選Configuration→Plugins&Bios，設定pcsx-rr。
重要的有：
BIOS(我習慣使用1001)
控制器(手把必須使用LilyPad，鍵盤估計可以直接設定)
CD-ROM(要載入的X4映像檔要在這裡設定)
※以下兩者可以使用和epsxe一樣的插件，如果有偏好可以直接複製過來
影像(我用預設的TAS Soft Graphics Plugin，請設定自己喜歡的大小，或是推薦Pete系列插件)
聲音(我用預設的TAS Sound Plugin，不過也推薦Eternal SPU Plugin)

(2) 讀取程式碼
File->Lua Scripting->New Lua Script Window，
(或是在打開遊戲後按Ctrl-L叫出這個視窗)
Browse選擇x4boost-20160814.lua，進入遊戲後點選run。

(3) File->Run CD開始進行遊戲
請注意PCSX-RR似乎沒有辦法在遊戲中回到設定畫面。
務必都先設定好再正式開始遊戲。
遊戲進行中可以使用Ctrl+A啟動/取消Boost，狀態會顯示在Lua Script視窗的Output Console。

----------------------------------------------------

以上，祝各位玩家武運昌隆。

Append (鴉片) 2016.08.14

Email: Append@gmail.com

FB: Appendko

※貼心小提醒：PS版X4~X6 Start+Select長按可以回標題畫面


