MatDEM 6.0 示例脚本集
====================

本仓库收录 MatDEM 6.0 公开发布版自带的示例脚本（examples2018、examples2019、examples2020、examples2021_22、examples2023_24、examples2025、examples2026、examplesModel），以及这些示例直接或间接引用的 fun 目录函数。所有示例均按原始目录与原始文件名整理，一个示例一个脚本，未做合并改写。

一、收录范围

- 8 个示例目录，共 270 个 .m 脚本
- fun 目录中被示例引用（含传递依赖）的 27 个 .m 函数
- 未收录：MatDEM 运行时（build、obj_Box、model、material 等发布版文件）、fun 目录中的加密 .p 文件、数据文件（.mat、.stl、.slx 等）与运行产物
- 代码口径以 MatDEM 6.0 公开发布版安装目录为准，不含开发版新增内容
- 3 个原为 GBK 编码的文件已转为 UTF-8，中文注释可正常显示：examples2018/testFun.m、examples2021_22/user_X_Joint2.m、examplesModel/user_Functions.m

二、目录结构

MatDEM-Examples/
  examples2018    71 个示例脚本
  examples2019    27 个示例脚本
  examples2020    31 个示例脚本
  examples2021_22 29 个示例脚本
  examples2023_24 30 个示例脚本
  examples2025    32 个示例脚本
  examples2026    26 个示例脚本
  examplesModel   24 个示例脚本
  fun/            27 个被示例引用的依赖函数
  README.md       本说明与示例索引
  LICENSE         Apache License 2.0 许可全文
  .gitignore      运行产物排除规则

三、使用说明

1. 运行环境：MatDEM 6.0（MATLAB R2023a 及以上）公开发布版。示例脚本依赖发布版运行时，本仓库不包含这些加密文件。
2. 建议把 examples2018 ~ examples2026、examplesModel 以及 fun 目录放到 MatDEM 安装根目录（与 build.m、obj_Box.p 等文件同级）后再运行。脚本中的 fun/xxx.m 与 TempModel/xxx.mat 均按该根目录相对路径引用。
3. 多步示例按文件名序号依次运行：如 user_BoxSlope1 → 2 → 3；后一步通过 load('TempModel/xxx.mat') 读取前一步保存的结果。索引中“前序”列给出所需的 TempModel 文件。
4. 运行产物会写入 TempModel/、data/、gif/ 等目录或 *.mat 文件，已在 .gitignore 中排除。
5. 示例中还引用了少量未随本仓库提供的数据文件（如 .stl、.mat 初始数据）；除“前序”列所列脚本间依赖外，其余外部数据请从原始发布版对应目录获取。

四、示例索引

说明列取自脚本顶部注释原文；主要接口列为脚本实际调用的对象、函数库与 d 对象方法（按出现顺序，最多 5 个）；依赖列列出脚本直接引用或通过 fun/ 目录路径引用的本仓库函数，以及 load 读取的前序 TempModel 文件。

examples2018（71 个）
--------------------------------
基础入门：Box 系列（单轴、直剪、三轴、边坡、隧道、TBM）、L2 系列

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| XYZ2Surf.m | converting scattered XYZ data to digital elevation model, which can be | fs; mfs | - |
| funtest.m | - | - | - |
| testFun.m | FUNTEST 此处显示有关此函数的摘要 | - | - |
| user_3AxialNew1.m | step1: packing of model | obj_3AxisTester; mfs; d.balance, d.showFilter, d.show, d.clearData, d.recordCalHour | - |
| user_3AxialNew2.m | step2: assign formal mechanical parameters | modelStatus; d.balance, d.showFilter, d.show, d.clearData, d.recordCalHour | 前序: 3AxialTest1 |
| user_3AxialNew3.m | set the parameters of numerical simulation | modelStatus; d.calculateData, d.setStandarddT, d.recordStatus, d.clearData, d.balance | 前序: 3AxialTest2 |
| user_Box3DJointStress1.m | make a box model, which will be put on a slope | obj_Box; fs; mfs; d.showFilter, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_Box3DJointStress2.m | set the material of the model | material; d.calculateData, d.getModel, d.groupMat2Model, d.resetStatus, d.balanceBondedModel0 | 前序: 3DJointStress1 |
| user_Box3DJointStress3.m | initialize model | triangle; Tool_Cut; fs; mfs; d.calculateData, d.deleteConnection, d.getModel, d.setModel, d.resetStatus | 前序: 3DJointStress2 |
| user_Box3DSlope0.m | This file is used to create surface of model layers | fs; mfs | - |
| user_Box3DSlope1.m | initial model | obj_Box; Tool_Cut; fs; d.breakGroup, d.show, d.makeModelByGroups, d.defineWallElement, d.getGroupId | - |
| user_Box3DSlope2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.addGroup, d.protectGroup, d.delGroup | fun: applyRegionFilter; 前序: 3DSlope1 |
| user_Box3DSlope3.m | setup of calculation | modelStatus; d.calculateData, d.show, d.getModel, d.setModel, d.breakGroupOuter | 前序: 3DSlope2 |
| user_BoxCrash1.m | step1: packing the elements | obj_Box; fs; d.breakGroup, d.showData, d.show | - |
| user_BoxCrash2.m | set the material of the model | material; d.calculateData, d.getModel, d.delElement, d.setData, d.show | 前序: BoxCrash1 |
| user_BoxCrash3.m | set the drawing of result during iterations | ufs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: BoxCrash2 |
| user_BoxCuTestNew1and2.m | set parameters for material training | obj_Box; material; fs; mfs; d.show, d.balance | - |
| user_BoxCuTestNew3.m | set the file saving | modelStatus; fs; mfs; d.calculateData, d.setStandarddT, d.clearData, d.balance, d.recordStatus | 前序: CuTestNew1 |
| user_BoxMatTraining.m | set parameters for material training | obj_Box; material; mfs | - |
| user_BoxMixMat1.m | build the geometrical model | obj_Box; fs; mfs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxMixMat2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.delElement, d.addGroup, d.setGroupMat | 前序: BoxMixMat1 |
| user_BoxMixMat3.m | - | material; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: BoxMixMat2 |
| user_BoxModel1.m | build the geometrical model | obj_Box; fs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxModel2.m | set the material of the model | material; Tool_Cut; d.calculateData, d.getModel, d.makeModelByGroups, d.setGroupMat, d.groupMat2Model | 前序: BoxModel1 |
| user_BoxModel3.m | - | modelStatus; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.balance | 前序: BoxModel2 |
| user_BoxModelBlockTest.m | generate seismic wave and make receivers to record data of seismic wave | mfs; d.calculateData, d.getModel, d.resetStatus, d.clearData, d.recordCalHour | 前序: BoxModel2 |
| user_BoxPile1.m | step1: packing the elements | obj_Box; fs; mfs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxPile2.m | set the material of the model | material; fs; mfs; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.addElement | 前序: BoxPile1 |
| user_BoxPile3.m | initializing | modelStatus; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.breakGroup | 前序: BoxPile2 |
| user_BoxShear0.m | make a box model, which will be put on a slope | obj_Box; fs; mfs; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxShear1.m | make object of shearBox | obj_Box; fs; mfs; d.getGroupId, d.addGroup, d.group2Obj, d.addElement, d.setClump | fun: getColumnFilter, makeDisc; 前序: BoxShear0 |
| user_BoxShear2.m | set the material of the model | material; d.calculateData, d.getModel, d.groupMat2Model, d.resetStatus, d.breakGroup | 前序: BoxShear1 |
| user_BoxShear3.m | initializing | modelStatus; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.moveGroup | 前序: BoxShear2 |
| user_BoxShearTorsional3.m | initializing | modelStatus; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.addGroup | 前序: BoxShear2 |
| user_BoxSlope1.m | make a box model, which will be put on a slope | obj_Box; fs; mfs; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxSlope2.m | step1: packing the elements | obj_Box; fs; mfs; d.group2Obj, d.delElement, d.show, d.addElement, d.addGroup | 前序: BoxSlope1 |
| user_BoxSlope3.m | .mat files will be saved in the folder data/step | modelStatus; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.balance | 前序: BoxSlope2 |
| user_BoxSlopeNet1.m | make a box model, which will be put on a slope | obj_Box; fs; mfs; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxSlopeNet2.m | step1: packing the elements | obj_Box; fs; mfs; d.group2Obj, d.addElement, d.addGroup, d.rotateGroup, d.moveGroup | 前序: BoxSlopeNet1 |
| user_BoxSlopeNet3.m | .mat files will be saved in the folder data/step | modelStatus; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.balance | 前序: BoxSlopeNet2 |
| user_BoxStruct0.m | build the geometrical model | obj_Box; fs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxStruct1.m | delele elements | material; mfs; d.calculateData, d.getModel, d.showFilter, d.delElement, d.addElement | fun: moveGroup2Center; 前序: BoxStruct0 |
| user_BoxStruct2.m | - | d.calculateData, d.getModel, d.addGroup, d.balance, d.show | 前序: BoxStruct1 |
| user_BoxStruct3.m | - | d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: BoxStruct2 |
| user_BoxTBMCutter1.m | build the geometrical model | obj_Box; fs; mfs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData, d.showFilter | - |
| user_BoxTBMCutter2.m | set the material of the model | material; fs; mfs; d.calculateData, d.getModel, d.delElement, d.getGroupId, d.addGroup | fun: makeHob; 前序: BoxTBMCutter1 |
| user_BoxTBMCutter3.m | initializing | modelStatus; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.show | 前序: BoxTBMCutter2 |
| user_BoxTunnel1.m | build the geometrical model | obj_Box; fs; mfs; d.balance, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxTunnel2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.groupMat2Model, d.resetStatus, d.balanceBondedModel0 | fun: getColumnFilter; 前序: BoxTunnel1 |
| user_BoxTunnel3.m | initialize model | fs; d.calculateData, d.deleteConnection, d.getModel, d.setModel, d.resetStatus | 前序: BoxTunnel2 |
| user_BoxTunnelNew1.m | build the geometrical model | obj_Box; fs; mfs; d.balance, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxTunnelNew2.m | set the material of the model | material; fs; mfs; d.calculateData, d.getModel, d.groupMat2Model, d.resetStatus, d.getGroupId | fun: getColumnFilter, makeRing; 前序: BoxTunnelNew1 |
| user_BoxTunnelNew3.m | initialize model | fs; d.calculateData, d.deleteConnection, d.getModel, d.setModel, d.resetStatus | 前序: BoxTunnelNew2 |
| user_BoxUniaxialTest.m | step 1: make random model | obj_Box; material; fs; mfs; d.show, d.balance | - |
| user_L2Earthquake1.m | build the geometrical model | obj_Box; fs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_L2Earthquake2.m | initilization | material; Tool_Cut; d.calculateData, d.getModel, d.makeModelByGroups, d.setGroupMat, d.groupMat2Model | 前序: BoxEarthquake1 |
| user_L2Earthquake3.m | move left boundary to generate compressive wave | d.calculateData, d.getModel, d.resetStatus, d.setStandarddT, d.moveBoundary | 前序: BoxEarthquake2 |
| user_L2LandSubsidence1.m | build the geometrical model | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_L2LandSubsidence2.m | set the material of the model | material; Tool_Cut; d.calculateData, d.getModel, d.makeModelByGroups, d.setGroupMat, d.defineWallElement | 前序: BoxLandSubsidence1 |
| user_L2LandSubsidence3.m | initializing parameters | d.calculateData, d.balanceBondedModel0, d.balance, d.getModel, d.setModel | 前序: BoxLandSubsidence2 |
| user_L2Model3Exploision.m | note: run user_BoxModel1 and 2 before runing the code | fs; d.calculateData, d.addGroup, d.showFilter, d.recordStatus, d.getModel | 前序: BoxModel2 |
| user_L2SoilCrackNew1.m | the example shows how to build a model without the Obj_Box | material; fs; d.setUIoutput, d.addMaterial, d.setBuild, d.setModel, d.balance | - |
| user_L2SoilCrackNew2.m | 1. determine the surface of the model | fs; d.calculateData, d.setUIoutput, d.recordStatus, d.clearData, d.show | 前序: SoilCrack1 |
| user_L2TunnelHeat1.m | build the geometrical model | obj_Box; fs; mfs; d.show, d.balance, d.clearData, d.recordCalHour, d.calculateData | - |
| user_L2TunnelHeat2.m | initialize model | material; mfs; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.getGroupId | fun: getColumnFilter, makeRing; 前序: BoxTunnelHeat1 |
| user_L2TunnelHeat3.m | note: this is an example to show thermomechanical coupling | fs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: BoxTunnelHeat2 |
| user_TestAllCodes.m | copy all the examples2018 to the root folder of the MatDEM | - | - |
| user_TestAllL2Code.m | step2: test 3D complex examples2018 | - | - |
| user_TwoBalls.m | This | material; d.addMaterial, d.setBuild, d.setModel, d.balance, d.show | - |
| user_TwoBallsHM.m | This | material; d.addMaterial, d.setBuild, d.setModel, d.balance, d.show | - |
| user_makeGIF.m | - | fs; d.calculateData, d.showFilter, d.show | - |

examples2019（27 个）
--------------------------------
L3 进阶：蒙特卡洛、地热、孔隙渗流、辊压与 3D 边坡

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| user_L3BoxMonteCarlo1.m | build the geometrical model | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_L3BoxMonteCarlo2.m | set the material of the model | material; Tool_Cut; d.calculateData, d.getModel, d.makeModelByGroups, d.setGroupMat, d.groupMat2Model | 前序: BoxMonteCarlo1 |
| user_L3BoxMonteCarlo2_3.m | the slope model is added one by one here | material; modelStatus; Tool_Cut; mfs; d.calculateData, d.getModel, d.setModel, d.setGroupMat, d.groupMat2Model | 前序: BoxMonteCarlo2 |
| user_L3BoxMonteCarlo3.m | define the parameters of the slopes | fs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: BoxMonteCarlo2_3 |
| user_L3BoxMonteCarlo4Find.m | the file is used to analyse the data of MonteCarlo3 | d.setData | - |
| user_L3GeoThermalBox1.m | step1: packing the elements | obj_Box; fs; d.breakGroup, d.delElement, d.show, d.clearData, d.recordCalHour | - |
| user_L3GeoThermalBox2.m | set the material of the model | material; d.calculateData, d.getModel, d.setGroupMat, d.groupMat2Model, d.balanceBondedModel0 | 前序: GeoThermalBox1 |
| user_L3GeoThermalBox3.m | this code is used simulate the moisture-heat test in Suzhou | material; pore; fs; d.calculateData, d.getModel, d.deleteConnection, d.addGroup, d.setGroupId | fun: setGroupId; 前序: GeoThermalBox2 |
| user_L3PoreFlood1.m | step1: packing the elements | obj_Box; fs; d.breakGroup, d.delElement, d.clearData, d.recordCalHour, d.calculateData | - |
| user_L3PoreFlood2.m | set the material of the model | material; d.calculateData, d.getModel, d.addGroup, d.delElement, d.setGroupMat | 前序: PoreFlood1 |
| user_L3PoreFlood3.m | set the material of the model | material; pore; fs; d.calculateData, d.getModel, d.deleteConnection, d.show, d.balance | 前序: PoreFlood2 |
| user_L3PoreHydraulic1.m | step1: packing the elements | obj_Box; fs; d.breakGroup, d.delElement, d.clearData, d.recordCalHour, d.calculateData | - |
| user_L3PoreHydraulic2.m | set the material of the model | material; d.calculateData, d.getModel, d.setGroupMat, d.groupMat2Model, d.balanceBondedModel0 | 前序: PoreHydraulic1 |
| user_L3PoreHydraulic3.m | initializing the model | pore; fs; d.calculateData, d.getModel, d.deleteConnection, d.show, d.balance | 前序: PoreHydraulic2 |
| user_L3PoreHydraulicStatic3.m | set the material of the model | material; pore; Tool_Cut; fs; d.calculateData, d.getModel, d.deleteConnection, d.setSurfBond, d.show | 前序: PoreHydraulic2 |
| user_L3PorePermeability1.m | step1: packing the elements | obj_Box; fs; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_L3PorePermeability2.m | set the material of the model | material; d.calculateData, d.getModel, d.setGroupMat, d.groupMat2Model, d.balanceBondedModel0 | 前序: PorePermeability1 |
| user_L3PorePermeability3.m | test the permeability of sample | material; pore; fs; d.calculateData, d.getModel, d.deleteConnection, d.resetStatus, d.delElement | 前序: PorePermeability2 |
| user_L3Roller1.m | This | obj_Box; material; fs; mfs; d.delElement, d.addElement, d.addGroup, d.showFilter, d.show | fun: makeDisc |
| user_L3Roller2.m | set the material of the model | material; ufs; d.calculateData, d.getModel, d.showFilter, d.show, d.setStandarddT | 前序: Roller1 |
| user_L3lps3DSlope.m | - | - | - |
| user_L3lps3DSlope0.m | This file is used to create surface of model layers | Tool_Cut; fs; mfs | 前序: lps_Slope |
| user_L3lps3DSlope1.m | initial model | obj_Box; fs; d.breakGroup, d.show, d.makeModelByGroups, d.defineWallElement, d.getGroupId | 前序: lps_slopeSurface2 |
| user_L3lps3DSlope2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.protectGroup, d.delGroup, d.makeModelByGroups | fun: applyRegionFilter; 前序: lps_3DSlope1 |
| user_L3lps3DSlope3.m | setup of the calculation | modelStatus; d.calculateData, d.getModel, d.setModel, d.breakGroupOuter, d.breakGroup | 前序: lps_3DSlope2 |
| user_L3lpsXYZ2Surf.m | converting scattered XYZ data to digital elevation model, which can be | fs; mfs | - |
| user_TestAllL3Codes.m | run the code to test all the examples | - | - |

examples2020（31 个）
--------------------------------
撞击、波与地月、水力压裂、孔隙 3D、螺旋输送机、辊子

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| user_BoxCrash1.m | step1: packing the elements | obj_Box; fs; ContactModel; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | fun: normalContact |
| user_BoxCrash2.m | set the material of the model | material; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.setData | 前序: BoxCrash1 |
| user_BoxCrash2Drill.m | Excavation process example. Please run the user_BoxCrash1.m first | d.calculateData, d.getModel, d.delElement, d.balanceBondedModel0, d.resetStatus | 前序: BoxCrash1 |
| user_BoxCrash3.m | set the drawing of result during iterations | ufs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: BoxCrash2 |
| user_BoxWave1.m | step1: packing the elements | obj_Box; fs; mfs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxWave2.m | set the material of the model | material; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.moveGroup | 前序: BoxWave1 |
| user_BoxWave3.m | in this code, we will learn how to generate seismic wave and make | d.calculateData, d.getModel, d.setModel, d.resetStatus, d.addGroup | fun: defineSphereGroup, setGroupId; 前序: BoxWave2 |
| user_EarthMoon1.m | make a box model, which will be put on a slope | obj_Box; fs; mfs; d.showFilter, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_EarthMoon2.m | set the material of the model | obj_Box; material; fs; mfs; planetfs; d.group2Obj, d.addElement, d.addGroup, d.delElement, d.show | 前序: EarthMoon1 |
| user_EarthMoon3.m | set the drawing of result during iterations | planetfs; d.calculateData, d.getModel, d.resetStatus, d.balance, d.recordStatus | 前序: EarthMoon2 |
| user_L3HydraulicBlock1.m | step1: packing the elements | obj_Box; fs; mfs; d.breakGroup, d.delElement, d.moveGroup, d.addFixId, d.clearData | - |
| user_L3HydraulicBlock2.m | set the material of the model | material; d.calculateData, d.getModel, d.addElement, d.addGroup, d.minusGroup | fun: make3DCurve; 前序: HydraulicBlock1 |
| user_L3HydraulicBlock3.m | apply initial stress on the model | material; d.calculateData, d.getModel, d.resetStatus, d.moveGroup, d.addGroup | 前序: HydraulicBlock2 |
| user_L3HydraulicBlock4.m | initializing the model | pore; fs; d.calculateData, d.deleteConnection, d.getModel, d.resetStatus, d.findNearestId | 前序: HydraulicBlock3 |
| user_L3HydraulicBlockTest2.m | set the material of the model | material; d.calculateData, d.getModel, d.delElement, d.resetStatus, d.removeFixId | 前序: HydraulicBlock1 |
| user_L3HydraulicBlockTest3.m | set parameters of test | fs; d.calculateData, d.getModel, d.resetStatus, d.moveGroup, d.addGroup | 前序: HydraulicBlockTest2 |
| user_Pore3dTest1.m | step1: packing the elements | obj_Box; fs; mfs; d.balance, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_Pore3dTest2.m | initializing the model | pore; fs; d.calculateData, d.getModel, d.resetStatus, d.showFilter | - |
| user_Pore3dTest2_crack.m | initializing the model | pore; fs; pfs3d; d.calculateData, d.getModel, d.resetStatus, d.showFilter | - |
| user_PoreTunnel1.m | build the geometrical model | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_PoreTunnel2.m | set the material of the model | material; mfs; d.calculateData, d.addFixId, d.getModel, d.getGroupId, d.addGroup | fun: getColumnFilter, makeRing; 前序: PoreTunnel1 |
| user_PoreTunnel3.m | initializing the model | pore; fs; pfs; d.calculateData, d.getModel, d.resetStatus, d.findNearestId, d.show | 前序: PoreTunnel2 |
| user_Roller1New.m | run the file user_RollerAuthorization.m | obj_Box; material; fs; mfs; ufs; d.delElement, d.addElement, d.addGroup, d.groupMat2Model, d.showFilter | fun: makeDisc |
| user_Roller1NewPack.m | - | - | - |
| user_Roller2New.m | run the file user_RollerAuthorization.m | d.calculateData, d.getModel, d.showFilter, d.setStandarddT, d.rotateGroup | 前序: Roller1 |
| user_Roller2NewPack.m | - | - | - |
| user_RollerAuthorization.m | 这个代码演示了如何授权代码的使用 | - | - |
| user_ScrewConveyor1.m | make a box model, which will be put on a slope | obj_Box; fs; mfs; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_ScrewConveyor2.m | - | obj_Box; material; fs; mfs; d.group2Obj, d.addElement, d.addGroup, d.minusGroup, d.delElement | fun: getColumnFilter, makeDisc, makeHelix; 前序: Screw1 |
| user_ScrewConveyor3.m | - | d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: Screw2 |
| user_TestAll2020Codes.m | run the code to test all the examples | - | - |

examples2021_22（29 个）
--------------------------------------
压实、高径比与电池、熔岩、颗粒迁移、砂贯入、X 节理

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| user_BoxCompaction1.m | set of the sand sample | obj_Box; material; fs; mfs; d.breakGroup, d.delElement, d.groupMat2Model, d.addElement, d.setClump | - |
| user_BoxCompaction2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.groupMat2Model, d.addGroup, d.balanceBondedModel | 前序: BoxCompaction1 |
| user_BoxCompaction3.m | reduce stiffness of topPlaten | mfs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.show | 前序: BoxCompaction2 |
| user_BoxCompactionShock1.m | set the grain size and box size | obj_Box; childModel; fs; mfs; d.setData, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxCompactionShock2.m | （1）名义振幅：分别取0.6mm、1.0mm、1.5mm、2.0mm； | mfs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.delElement | fun: defineSphereGroup, setGroupId; 前序: BoxCompactionShock1 |
| user_BoxPorosity2D3D.m | set the grain size and box size | obj_Box; material; childModel; fs; mfs; d.groupMat2Model, d.breakGroup, d.setData, d.showFilter, d.show | - |
| user_BoxPorosity2D3Ds.m | - | - | - |
| user_BoxTunnelNew1R.m | build the geometrical model | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxTunnelNew2R.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.getGroupId, d.addGroup, d.delElement | fun: getColumnFilter, makeRing; 前序: PoreTunnel1 |
| user_BoxTunnelNew3R.m | initialize model | pore; pfs; d.calculateData, d.getModel, d.breakGroup, d.resetStatus, d.findNearestId | 前序: PoreTunnel2 |
| user_HighSizeRatio.m | set the grain size and box size | obj_Box; childModel; fs; mfs; d.setData, d.showFilter, d.show, d.clearData, d.recordCalHour | - |
| user_HighSizeRatioBattery.m | set the grain size and box size | obj_Box; childModel; fs; mfs; d.showFilter, d.setData, d.show, d.clearData, d.recordCalHour | - |
| user_LavaBlock1.m | step1: packing the elements | obj_Box; fs; mfs; d.breakGroup, d.delElement, d.clearData, d.recordCalHour, d.calculateData | - |
| user_LavaBlock2.m | set the material of the model | material; d.calculateData, d.addFixId, d.getModel, d.resetStatus, d.delElement | 前序: LavaBlock1 |
| user_LavaBlock3.m | apply initial stress on the model | material; d.calculateData, d.getModel, d.resetStatus, d.addGroup, d.setClump | 前序: LavaBlock2 |
| user_LavaBlock4.m | initializing the model | pore; fs; d.calculateData, d.getModel, d.resetStatus, d.findNearestId, d.show | 前序: LavaBlock3 |
| user_ParticleMigration1.m | - | obj_Box; fs; mfs; pfs3d; d.addElement, d.addGroup, d.delElement, d.moveGroup, d.show | - |
| user_ParticleMigration2.m | - | fs; pfs3d; d.calculateData, d.getModel, d.resetStatus, d.breakGroup, d.addFixId | 前序: ParticleMigration1 |
| user_Pore3dCoupleTest1.m | step1: packing the elements | obj_Box; fs; mfs; d.balance, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_Pore3dCoupleTest2.m | please run user_Pore3dTest1.m first | material; d.calculateData, d.getModel, d.resetStatus, d.show, d.removeFixId | 前序: pore3dCoupleTest1 |
| user_Pore3dCoupleTest3.m | p.setPlaten('fix') | d.calculateData, d.getModel, d.resetStatus, d.showFilter, d.balance | - |
| user_SandPenetration1.m | step1: packing the elements | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData | - |
| user_SandPenetration2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.delElement, d.setGroupMat, d.groupMat2Model | fun: makeDisc; 前序: Sand_Penetration1 |
| user_SandPenetration3.m | - | modelStatus; d.calculateData, d.getModel, d.setStandarddT, d.balance, d.show | 前序: Sand_Penetration2 |
| user_TestAll2021Codes.m | run the code to test all the examples | - | - |
| user_TwoPore.m | - | fs | - |
| user_X_Joint1.m | end initial model | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_X_Joint2.m | B.setPlatenFixId() | material; Tool_Cut; d.calculateData, d.getModel, d.connectGroup, d.addGroup, d.groupMat2Model | 前序: X_Joint11 |
| user_X_Joint3.m | - | d.calculateData, d.getModel, d.setModel, d.resetStatus, d.balance | 前序: X_Joint12 |

examples2023_24（30 个）
--------------------------------------
搅拌、BoxShock 冲击、DigSimple 挖掘、力链、TwoPhaseTransfer

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| TwoPhaseTransfer.m | run in afterBalance, obj refer to *d.mo | - | - |
| user_BallInFrame.m | parameters | material; fs; d.setUIoutput, d.addMaterial, d.setBuild, d.setModel, d.show | - |
| user_Blender0.m | 基本尺寸 | mfs; bfs | fun: makeColumn, makeDisc |
| user_Blender0_makeFiber.m | 1.generate fiber | fs; bfs | 前序: Blender0 |
| user_Blender1.m | - | obj_Box; fs; mfs; d.addElement, d.addGroup, d.delElement, d.balance, d.rotateGroup | fun: makeColumn; 前序: Blender0 |
| user_Blender1_Fiber.m | - | obj_Box; fs; mfs; d.addElement, d.addGroup, d.delElement, d.balance, d.show | fun: makeColumn, setGroupId; 前序: Blender0, fiber |
| user_Blender1_Water.m | - | obj_Box; fs; mfs; d.addElement, d.addGroup, d.delElement, d.balance, d.rotateGroup | fun: makeColumn; 前序: Blender0 |
| user_BoxShock1.m | code for 2024 training | obj_Box; fs; d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxShock1Train.m | improved from code of 2023 training | obj_Box; fs; d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxShock2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.resetStatus, d.groupMat2Model, d.balanceBondedModel0 | 前序: BoxShock1 |
| user_BoxShock3.m | regular basic set of the model | triangle; mfs; casefs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | fun: setGroupId; 前序: BoxShock2 |
| user_BoxShockDAS1.m | code for 2023 training | obj_Box; fs; ContactModel; d.show, d.clearData, d.recordCalHour, d.calculateData | fun: setHertzMindlin |
| user_BoxShockDAS2.m | set the material of the model, improved from code of 2023 training | material; mfs; casefs; d.calculateData, d.getModel, d.resetStatus, d.groupMat2Model, d.balanceBondedModel0 | fun: make3DCurve; 前序: ShockDAS1 |
| user_BoxShockDAS3.m | regular basic set of the model | triangle; mfs; casefs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: ShockDAS2 |
| user_DigSimpleInitialization.m | build the geometrical model | obj_Box; material; fs; mfs; d.show, d.breakGroup, d.clearData, d.recordCalHour, d.calculateData | fun: make3DCurve; 前序: DigSimple1 |
| user_DigSimpleSolver.m | untitled Add summary here | d.rotateGroup, d.show, d.balance, d.recordStatus, d.clearData | - |
| user_HighSizeRatioLayer1.m | set the grain size and box size | obj_Box; childModel; fs; mfs; d.setData, d.showFilter, d.show, d.delElement, d.group2Obj | - |
| user_HighSizeRatioLayer2.m | make a big box for the simulation | obj_Box; mfs; d.addElement, d.addGroup, d.show | fun: makeDisc; 前序: highSizeRatioC1, highSizeRatioC2, highSizeRatioC3 |
| user_Mixer1.m | start define the struct objects | obj_Box; material; Tool_Motion; fs; mfs; d.delElement, d.addElement, d.addGroup, d.setClump, d.addFixId | fun: makeDisc, obj2cell |
| user_Mixer2.m | set the material of the model | material; fs; casefs; d.resetStatus, d.setStandarddT, d.addGroup, d.addRecordProp, d.show | - |
| user_Mixer2_2.m | set the material of the model | material; fs; casefs; d.resetStatus, d.setStandarddT, d.addGroup, d.addRecordProp, d.show | fun: setGroupId |
| user_SandProuction0.m | determine the box size | obj_Box; childModel; fs; mfs; d.show, d.delElement, d.clearData, d.recordCalHour, d.calculateData | - |
| user_SandProuction1.m | 2x+y-5=0左下侧\\2x-y-7=0右下侧 | obj_Box; fs; d.addGroup, d.group2Obj, d.addElement, d.setClump, d.moveGroup | fun: makeWallObj |
| user_SandProuction2.m | initializing the model | material; fs; d.calculateData, d.getModel, d.resetStatus, d.groupMat2Model, d.addFixId | - |
| user_SandProuction3.m | initializing the model | fs; d.calculateData, d.getModel, d.resetStatus, d.addFixId, d.moveGroup | - |
| user_SedimentInCylinder.m | - | obj_Box; fs; mfs; d.delElement, d.getModel, d.show | fun: limitFrameInCylinder, makeColumn |
| user_TestAll2024Codes.m | run the code to test all the examples | - | - |
| user_jacked_pipe_piles1.m | +++++++++++++++++++第1步：分层制样++++++++++++++++++++ | obj_Box; mfs; d.addElement, d.addGroup, d.delElement, d.show, d.moveGroup | fun: layeredball; 前序: jacked_pipe_piles_1, jacked_pipe_piles_2 |
| user_jacked_pipe_piles2.m | +++++++++++++++++++第2步：压桩++++++++++++++++++++ | mfs; d.delElement, d.addElement, d.addGroup, d.moveGroup, d.getGroupId | 前序: jacked_pipe_piles33, jacked_pipe_piles_2 |
| user_makeforcechain.m | 在matlab里运行，fun目录下 | d.show | 前序: jacked_pipe_piles |

examples2025（32 个）
--------------------------------
BoxNonlinear 非线性接触、爆炸、降雨边坡、放矿、TriDig

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| user_BoxFramePeriod1.m | define parameters | obj_Box; fs; d.delElement, d.balance, d.setStandarddT, d.show | - |
| user_BoxFramePeriod2.m | assign new material | material; fs; d.resetStatus, d.addMaterial, d.groupMat2Model, d.balanceBondedModel0, d.breakGroup | - |
| user_BoxFramePeriod3.m | set the loading | fs; d.resetStatus, d.setStandarddT, d.balance, d.recordStatus, d.show | - |
| user_BoxNonlinear1.m | start define the struct objects | obj_Box; fs; d.setFrame, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxNonlinear2.m | set the material of the model | material; casefs; d.calculateData, d.getModel, d.resetStatus, d.delElement, d.setGroupMat | 前序: BoxAT3D1R0.1-0.25aNum115609, BoxNonlinear1 |
| user_BoxNonlinear3.m | regular basic set of the model | casefs; d.calculateData, d.showC, d.getModel, d.setModel, d.resetStatus | 前序: BoxNonlinear2 |
| user_MissileExplosion1.m | step1: packing the elements | obj_Box; fs; ContactModel; d.breakGroup, d.setFrame, d.show, d.clearData, d.recordCalHour | fun: normalContact |
| user_MissileExplosion2.m | set the material of the model | material; fs; mfs; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.setData | fun: make3DCurve; 前序: MissileExplosion1 |
| user_MissileExplosion3.m | - | triangle; mfs; ufs; casefs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: MissileExplosion2 |
| user_MissileExplosion3D1.m | step1: packing the elements | obj_Box; fs; ContactModel; d.breakGroup, d.setFrame, d.show, d.clearData, d.recordCalHour | fun: normalContact |
| user_MissileExplosion3D2.m | set the material of the model | material; fs; mfs; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.setData | fun: make3DCurve; 前序: BoxCrash1R2.5-distri0.2aNum584471, MissileExplosion3D1 |
| user_MissileExplosion3D3.m | - | triangle; mfs; ufs; casefs; d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: MissileExplosion3D2 |
| user_PoreAdsorption1.m | step1: packing the elements | obj_Box; fs; d.breakGroup, d.delElement, d.show, d.clearData, d.recordCalHour | - |
| user_PoreAdsorption2.m | set the material of the model | material; d.calculateData, d.getModel, d.setGroupMat, d.groupMat2Model, d.balanceBondedModel0 | 前序: PoreAdsorption1 |
| user_PoreAdsorption3.m | set the material of the model | material; pore; fs; d.calculateData, d.getModel, d.deleteConnection, d.addGroup, d.setGroupId | fun: setGroupId; 前序: PoreAdsorption2 |
| user_RainfallSlope1.m | build the geometrical model | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_RainfallSlope2.m | set the material of the model | material; Tool_Cut; d.calculateData, d.getModel, d.makeModelByGroups, d.show, d.groupMat2Model | 前序: RainfallSlope1 |
| user_RainfallSlope3.m | - | modelStatus; fs; d.calculateData, d.getModel, d.setModel, d.setStandarddT, d.show | fun: getSurfaceFilter; 前序: RainfallSlope2 |
| user_SublevelCaving1.m | 堆积岩石试样 | obj_Box; fs; d.setFrame, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_SublevelCaving2.m | 堆积矿石试样 | obj_Box; fs; d.setFrame, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_SublevelCaving3.m | 切割岩石样本 | Tool_Cut; d.calculateData, d.getModel, d.delElement, d.addGroup, d.show | 前序: npscm_fks-1 |
| user_SublevelCaving4.m | 切割矿石样本 | Tool_Cut; d.calculateData, d.getModel, d.delElement, d.makeModelByGroups, d.show | 前序: npscm_ks-2 |
| user_SublevelCaving5.m | 组装试样 | obj_Box; fs; d.group2Obj, d.setFrame, d.addElement, d.addGroup, d.delElement | 前序: fks-1, ks-1 |
| user_SublevelCaving6.m | 开始放矿 | d.delElement, d.addFixId, d.show, d.setStandarddT, d.getModel | 前序: fksks-1 |
| user_TestAll2025Codes.m | run the code to test all the examples | - | - |
| user_TriDig1.m | define parameters | obj_Box; fs | - |
| user_TriDig2.m | cut the box to get round box | material; triangle; fs; mfs; casefs; trifs; d.delElement, d.addNewTriangle, d.setGroupMat, d.groupMat2Model, d.balanceBondedModel | - |
| user_TriDig3.m | define the first motion of bucket | Tool_Motion; fs; d.resetStatus, d.setStandarddT, d.balance, d.show, d.showTri | - |
| user_TwoBallsHM.m | This | material; d.addMaterial, d.setBuild, d.setModel, d.breakGroup, d.balance | fun: CommandHertz, CommandMindlin, setHertzMindlin |
| user_makeSeedDevice1.m | initialize model | obj_Box; d.addGroup, d.delElement, d.clearData, d.recordCalHour, d.calculateData | - |
| user_makeSeedDevice2.m | geometric parameters | Tool_Motion; fs; mfs; d.calculateData, d.getModel, d.addElement, d.addGroup, d.addFixId | fun: getColumnFilter, makeDisc; 前序: SeedSow1 |
| user_makeSeedDevice3.m | calculation para | casefs; d.calculateData, d.getModel, d.resetStatus, d.setStandarddT, d.moveBoundary | 前序: SeedSow2 |

examples2026（26 个）
--------------------------------
CO2 压裂、煤破碎、曲断层、激光破岩、推覆构造、临时道路、TriSlope、pkSlope

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| CO2Fracturing1.m | parameters | obj_Box; fs; mfs; d.delElement, d.addFixId, d.clearData, d.recordCalHour, d.calculateData | - |
| CO2Fracturing2.m | parameters | material; d.calculateData, d.balance, d.getModel, d.delElement, d.addFixId | 前序: CO2Fracturing1 |
| CO2Fracturing3.m | set parameters of test | fs; d.calculateData, d.getModel, d.resetStatus, d.addGroup, d.setClump | 前序: CO2Fracturing2 |
| CO2Fracturing4.m | build the pore network | pore; fs; pfs; d.calculateData, d.resetStatus, d.setStandarddT, d.balance, d.recordStatus | 前序: CO2Fracturing3 |
| user_CoalCrush1.m | define parameters | obj_Box; fs; d.delElement, d.show | - |
| user_CoalCrush2.m | step2: import roller STL, build chute and shell, bond BPM | material; triangle; fs; d.addNewTriangle, d.moveGroup, d.delElement, d.setFrame, d.groupMat2Model | - |
| user_CoalCrush3.m | step3: roller rotation and BPM fracture | Tool_Motion; fs; d.resetStatus, d.setStandarddT, d.balance, d.show, d.clearData | - |
| user_CurvedStrikeSlip1.m | 功能（第一步）：堆积弧形走滑模型的初始试样——15×15×3 km 三维模型箱，只开顶板、用框架边界约束。 | obj_Box; fs; d.setFrame, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_CurvedStrikeSlip2.m | 功能（第二步）：删顶板并用三角面拼出分段的刚性围墙，赋高强度岩石材料，形成走滑模型的围岩。 | material; triangle; d.calculateData, d.delElement, d.addNewTriangle, d.getModel, d.groupMat2Model | 前序: CurvedStrikeSlip1 |
| user_CurvedStrikeSlip3.m | 功能（第三步）：切出弧形走滑基底，让基底及对应墙体绕曲率中心分级旋转，模拟弧形走滑错动。 | d.calculateData, d.getModel, d.addGroup, d.addFixId, d.rotateGroup | fun: InpolygonBallid; 前序: CurvedStrikeSlip2 |
| user_LaserRock1.m | make a box model, which will be put on a slope | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData | - |
| user_LaserRock2.m | set the material of the model | material; d.calculateData, d.getModel, d.resetStatus, d.groupMat2Model, d.delElement | 前序: LaserRock1 |
| user_LaserRock3.m | 本脚本用于模拟激光照射岩石过程中，沿激光路径对岩石小球进行逐步弱化（半径按一定比例递减） | casefs; d.calculateData, d.getModel, d.resetStatus, d.recordStatus, d.showFilter | 前序: LaserRock2 |
| user_NappeStructure1.m | 功能（第一步）：堆积初始试样——建立二维模型箱、随机生成颗粒并重力沉积成密实试样。 | obj_Box; fs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_NappeStructure2.m | 功能（第二步）：把初始试样切成薄板，赋予弱岩材料并胶结成可推覆的岩层。 | material; d.calculateData, d.getModel, d.delElement, d.groupMat2Model, d.breakGroup | 前序: NappeStructure1 |
| user_NappeStructure3.m | 功能（第三步）：用左侧墙体匀速推挤岩层，形成沿底部滑脱层的推覆（逆冲）构造。 | d.calculateData, d.getModel, d.setStandarddT, d.moveGroup, d.balance | 前序: NappeStructure2 |
| user_TemporaryRoad3D_Step1_Soil.m | 第一步：底土制样 | obj_Box; d.calculateData, d.getModel, d.delElement, d.addGroup, d.setStandarddT | fun: RoadTrainingDRCase |
| user_TemporaryRoad3D_Step2_FillRoad.m | 第二步：铺板与填筑 | material; mfs; d.getModel, d.setGroupMat, d.groupMat2Model, d.addFixId, d.addElement | fun: RoadTrainingDRCase |
| user_TemporaryRoad3D_Step3_Wheel.m | 第三步：车轮通行 | d.show | fun: RoadTrainingDRCase |
| user_TestAll2026Codes.m | run the code to test all the examples | - | - |
| user_TriSlope0.m | Digital Elevation Model of model is saved in S, see Matlab commands | mfs | - |
| user_TriSlope1.m | - | obj_Box; fs | - |
| user_TriSlope2.m | - | material; triangle; fs; d.delElement, d.show, d.addNewTriangle, d.setFrame, d.showTri | - |
| user_TriSlope3.m | setup of calculation | modelStatus; fs; d.getModel, d.setModel, d.breakGroupOuter, d.breakGroup, d.setStandarddT | - |
| user_pkSlope1.m | 通过网格填充工具生成山体滑坡二维模型 | obj_Box; Tool_ParticlePacking; mfs; d.addElement, d.delElement, d.addGroup, d.setGroupId, d.clearData | fun: setGroupId |
| user_pkSlope2.m | 进行滑坡模拟 | d.calculateData, d.getModel, d.resetStatus, d.balance, d.clearData | 前序: PkSlope1 |

examplesModel（24 个）
----------------------------------
几何建模：函数生成几何体、锚杆、纤维、层、曲线与面模型

| 脚本 | 说明 | 主要接口 | 依赖 |
|---|---|---|---|
| Examples of geometric modeling.m | Examples of geometric modeling are provided in this folder | - | - |
| user_BoxFiberCouple1.m | make a box model, which will be put on a slope | obj_Box; fs; d.breakGroup, d.showFilter, d.group2Obj, d.clearData, d.recordCalHour | - |
| user_BoxFiberCouple2.m | Pipeline Dislocation Deformation | obj_Box; material; fs; mfs; d.breakGroup, d.addElement, d.addGroup, d.show, d.setClump | fun: getColumnFilter, makeRing, setGroupId; 前序: FiberCoupleSample |
| user_BoxFiberCouple3.m | apply body force on tube | d.calculateData, d.getModel, d.setModel, d.resetStatus, d.setStandarddT | 前序: FiberCouple2 |
| user_BoxLayer1.m | build the geometrical model | obj_Box; fs; mfs; d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_BoxLayer2.m | set the material of the model | material; fs; mfs; d.calculateData, d.getModel, d.getGroupId, d.addGroup, d.setGroupMat | 前序: BoxLayer1 |
| user_BoxWord1.m | end initial model | obj_Box; fs; mfs; d.breakGroup, d.show, d.clearData, d.recordCalHour, d.calculateData | - |
| user_BoxWord2.m | set the material of the model | material; mfs; d.calculateData, d.getModel, d.addGroup, d.makeModelByGroups, d.setClump | fun: applyRegionFilter; 前序: BoxWord1 |
| user_BoxWord3.m | - | modelStatus; d.calculateData, d.getModel, d.setModel, d.addFixId, d.moveBoundary | 前序: BoxWord2 |
| user_Cable.m | the code shows how to make noodles object from 2D disc | obj_Box; mfs; d.addElement, d.addGroup, d.setClump, d.resetStatus, d.balance | fun: make3DalongPath, makeDisc |
| user_ColumnShow.m | - | d.setData, d.showFilter, d.show | fun: mixGroupId |
| user_Columns1.m | This code show the mixture of clumps and basic elements | obj_Box; fs; mfs; d.addElement, d.addGroup, d.setClump, d.minusGroup, d.setData | fun: makeColumn, mixGroupId |
| user_Columns2.m | set the material of the model | material; d.calculateData, d.getModel, d.delElement, d.addGroup, d.moveGroup | 前序: Column1 |
| user_DropOnNet.m | using functions to build objects, modify and import objects | obj_Box; material; fs; mfs; d.addElement, d.addGroup, d.setClump, d.delElement, d.addFixId | fun: makeColumn, makeGIF, makeHob, setGroupId |
| user_Function2Object.m | 这个代码演示了如何利用函数来生成和修改物体，并将其导入到模型中 | obj_Box; fs; mfs; d.addElement, d.addGroup, d.setGroupId, d.show | fun: make3DCurve, makeColumn, makeHob, makeRing, setGroupId |
| user_Functions.m | 用于展示自定义函数和全局参数的使用 | fs | fun: makeColumn, makeDisc |
| user_L2MicroParticle1.m | build the geometrical model | obj_Box; fs; d.breakGroup, d.clearData, d.recordCalHour, d.calculateData, d.show | - |
| user_L2MicroParticle2.m | 1. load data | d.calculateData, d.getModel, d.setClump, d.delElement, d.showData | 前序: BoxMicroParticle1 |
| user_LineModel.m | this example includes: | obj_Box; d.delElement, d.addElement, d.addGroup, d.setClump, d.addFixId | fun: make3DCurve |
| user_TestAllCodesModel.m | run the code to test all the examples | - | - |
| user_createSurfaceNet.m | The function signature of mfs.create3Dsurface is: obj=mfs.create3Dsurface(x,y,z,ballR,Rrate,varargin), | fs; mfs | - |
| user_modelAnchor.m | - | fs; mfs | fun: makeDisc |
| user_modelExample.m | create a hob, define the size of a hob | fs; mfs | fun: makeColumn, makeHob |
| user_modelFiber.m | make objects | obj_Box; fs; mfs; d.addElement, d.addGroup, d.setClump, d.delElement, d.show | fun: make3DLine, makeRing, setGroupId |

五、fun 目录函数清单

| 函数 | 签名 | 被示例引用次数 |
|---|---|---|
| fun/CommandHertz.m | %hertz contact model | 1 |
| fun/CommandMindlin.m | %Mindlin contact model | 1 |
| fun/InpolygonBallid.m | function filterballid = InpolygonBallid(d,directions,gName,varargin22) | 1 |
| fun/RoadTrainingDRCase.m | function [out1,out2,out3,out4,out5,out6,out7,out8,out9]=RoadTrainingDRCase(action,args) | 3 |
| fun/applyRegionFilter.m | function sFilter=applyRegionFilter(regionFilter,sX,sY) | 3 |
| fun/defineSphereGroup.m | function defineSphereGroup(d,gName,centerx,centery,centerz,R) | 2 |
| fun/getColumnFilter.m | function filter=getColumnFilter(X,Y,Z,dipD,dipA,radius,height) | 9 |
| fun/getSurfaceFilter.m | function mSurfaceFilter=getSurfaceFilter(B,dh) | 1 |
| fun/layeredball.m | function layer1=layeredball(class,rate,Hight) | 1 |
| fun/limitFrameInCylinder.m | d=obj.dem; | 1 |
| fun/make3DCurve.m | function curveObj=make3DCurve(lineX,lineY,lineZ,ballR,Rrate) | 7 |
| fun/make3DLine.m | function obj=make3DLine(lineX,lineY,lineZ,ballR,Rrate) | 1 |
| fun/make3DalongPath.m | function allObj=make3DalongPath(obj2D,X,Y,Z,dDis,dAngle) | 1 |
| fun/makeColumn.m | function column=makeColumn(columnR,columnHeight,ballR,Rrate) | 10 |
| fun/makeDisc.m | function disc=makeDisc(discR,ballR) | 12 |
| fun/makeGIF.m | function fName=makeGIF(fName,indexBegin,interval,indexEnd,GIFType) | 1 |
| fun/makeHelicalLine.m | function obj=makeHelicalLine(outerR,curveHeight,circle,ballR,Rrate) | 0（由 makeHelix 间接调用） |
| fun/makeHelix.m | function helixObj=makeHelix(helixInnerR,helixOuterR,helixHeight,circle,ballR,Rrate) | 1 |
| fun/makeHob.m | function obj=makeHob(hobR,hobT,cutRate,ballR,Rrate) | 4 |
| fun/makeRing.m | function ringObj=makeRing(innerR,layerNum,minBallR,Rrate) | 7 |
| fun/makeWallObj.m | function P=CreateWallObj(SET,r,h)%var包不包括第一个点 | 1 |
| fun/mixGroupId.m | function newgId= mixGroupId(d) | 2 |
| fun/moveGroup2Center.m | function d=moveGroup2Center(B,gName) | 1 |
| fun/normalContact.m | %the code is used to calculate the normal force | 3 |
| fun/obj2cell.m | function objCells=obj2cell(allObj) | 1 |
| fun/setGroupId.m | function d=setGroupId(d) | 12 |
| fun/setHertzMindlin.m | function setHertzMindlin(d,isdT) | 2 |

六、来源与许可

示例代码摘自 MatDEM 6.0 公开发布版，版权归 MatDEM 开发者所有。本仓库以 Apache License 2.0 许可发布，许可全文见根目录 LICENSE 文件。本仓库仅做目录整理与编码统一，未改动脚本逻辑。

License

This repository is licensed under the Apache License 2.0 (see LICENSE).
The code is provided for learning, research, and AI model training under the terms of the license.

If you redistribute the code or derivative works, please retain the license text and attribution notices.
