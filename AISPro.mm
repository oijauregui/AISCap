<map version="2.2.0">
<!-- To view this file, you need LibreMind to make use of all feature. All basic functions can be used, when you download free mind mapping software FreeMind from http://freemind.sourceforge.net -->
<node CREATED="1610381621824" ID="ID_696401721" MODIFIED="1794436817575" TEXT="AISPro">
<font NAME="Lato" SIZE="12"/>
<hook NAME="MapStyle">
<properties ASSOCIATEDTEMPLATELOCATION="template:/standard-1.6.mm" EDGECOLORCONFIGURATION="#808080ff,#ff0000ff,#0000ffff,#00ff00ff,#ff00ffff,#00ffffff,#7c0000ff,#00007cff,#007c00ff,#7c007cff,#007c7cff,#7c7c00ff" FIT_TO_VIEWPORT="false" SHOW_TAGS="UNDER_NODES"/>
<tags CATEGORY_SEPARATOR="::"/>
<map_styles>
<stylenode LOCALIZED_TEXT="styles.root_node" STYLE="oval" UNIFORM_SHAPE="true" VGAP_QUANTITY="24 pt">
<font/>
<stylenode LOCALIZED_TEXT="styles.predefined" POSITION="bottom_or_right" STYLE="bubble">
<stylenode COLOR="#000000" ICON_SIZE="12 pt" ID="ID_271890427" LOCALIZED_TEXT="default" STYLE="fork">
<arrowlink/>
<font/>
<richcontent CONTENT-TYPE="plain/auto" TYPE="DETAILS"/>
<richcontent CONTENT-TYPE="plain/auto" TYPE="NOTE"/>
</stylenode>
<stylenode LOCALIZED_TEXT="defaultstyle.details"/>
<stylenode LOCALIZED_TEXT="defaultstyle.tags">
<font/>
</stylenode>
<stylenode LOCALIZED_TEXT="defaultstyle.attributes">
<font/>
</stylenode>
<stylenode BACKGROUND_COLOR="#ffffff" COLOR="#000000" LOCALIZED_TEXT="defaultstyle.note" TEXT_ALIGN="LEFT"/>
<stylenode LOCALIZED_TEXT="defaultstyle.floating">
<edge/>
<cloud/>
</stylenode>
<stylenode BACKGROUND_COLOR="#afd3f7" BORDER_COLOR="#afd3f7" BORDER_COLOR_LIKE_EDGE="false" LOCALIZED_TEXT="defaultstyle.selection"/>
</stylenode>
<stylenode LOCALIZED_TEXT="styles.user-defined" POSITION="bottom_or_right" STYLE="bubble">
<stylenode COLOR="#18898b" LOCALIZED_TEXT="styles.topic" STYLE="fork">
<font/>
</stylenode>
<stylenode COLOR="#cc3300" LOCALIZED_TEXT="styles.subtopic" STYLE="fork">
<font/>
</stylenode>
<stylenode COLOR="#669900" LOCALIZED_TEXT="styles.subsubtopic">
<font/>
</stylenode>
<stylenode ID="ID_67550811" LOCALIZED_TEXT="styles.important">
<icon/>
<arrowlink/>
</stylenode>
<stylenode BACKGROUND_COLOR="#255aba" BORDER_COLOR="#f9d71c" BORDER_COLOR_LIKE_EDGE="false" BORDER_DASH="CLOSE_DOTS" BORDER_DASH_LIKE_EDGE="false" BORDER_WIDTH="22 pt" BORDER_WIDTH_LIKE_EDGE="false" COLOR="#ffffff" LOCALIZED_TEXT="styles.flower" MAX_WIDTH="6 cm" MIN_WIDTH="3 cm" STYLE="oval" TEXT_ALIGN="CENTER"/>
</stylenode>
<stylenode LOCALIZED_TEXT="styles.AutomaticLayout" POSITION="bottom_or_right" STYLE="bubble">
<stylenode COLOR="#000000" LOCALIZED_TEXT="AutomaticLayout.level.root" SHAPE_HORIZONTAL_MARGIN="10 pt" SHAPE_VERTICAL_MARGIN="10 pt" STYLE="oval">
<font/>
</stylenode>
<stylenode COLOR="#0033ff" LOCALIZED_TEXT="AutomaticLayout.level,1">
<font/>
</stylenode>
<stylenode COLOR="#00b439" LOCALIZED_TEXT="AutomaticLayout.level,2">
<font/>
</stylenode>
<stylenode COLOR="#990000" LOCALIZED_TEXT="AutomaticLayout.level,3">
<font/>
</stylenode>
<stylenode COLOR="#111111" LOCALIZED_TEXT="AutomaticLayout.level,4">
<font/>
</stylenode>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,5"/>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,6"/>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,7"/>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,8"/>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,9"/>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,10"/>
<stylenode LOCALIZED_TEXT="AutomaticLayout.level,11"/>
</stylenode>
</stylenode>
</map_styles>
</hook>
<hook NAME="AutomaticEdgeColor"/>
<node CREATED="1774349333637" HGAP="299" ID="ID_570991151" MODIFIED="1794339464314" POSITION="right" TEXT="actors" VSHIFT="54">
<edge COLOR="#ff0000"/>
<node CREATED="1774341978008" ID="ID_916601206" MODIFIED="1774350615808" TEXT="Consumer"/>
<node CREATED="1774341982913" ID="ID_1144861734" MODIFIED="1774350625256" TEXT="Manager"/>
<node CREATED="1774342371900" ID="ID_1225199790" MODIFIED="1774350631942" TEXT="Creator"/>
</node>
<node CREATED="1774349382789" HGAP="50" ID="ID_548098647" MODIFIED="1794339464315" POSITION="right" TEXT="use cases" VSHIFT="191">
<edge COLOR="#0000ff"/>
<node CREATED="1774343081230" ID="ID_1135076319" MODIFIED="1794340305223" TEXT="Access and Management">
<node CREATED="1774040604796" ID="ID_1016714804" MODIFIED="1794340305455" TEXT="Registering an ai system with an orchestrator">
<icon BUILTIN="button_ok"/>
<node CREATED="1774040843189" ID="ID_1109461862" MODIFIED="1774040937297" TEXT="The ai system pushed the required information to the imaging study providing system. That systems autoconfigures the connection"/>
</node>
<node CREATED="1774343108486" ID="ID_766206906" MODIFIED="1774343111149" TEXT="Update"/>
<node CREATED="1774343111422" ID="ID_1257964027" MODIFIED="1774343113265" TEXT="Delete"/>
<node CREATED="1774343132604" ID="ID_550126710" MODIFIED="1774343143514" TEXT="Versions"/>
<node CREATED="1774039888389" ID="ID_1545273595" MODIFIED="1794340305457" TEXT="Broadcast for ai systems">
<node CREATED="1774039899420" ID="ID_889564707" MODIFIED="1774040107070" TEXT="A imaging study providing systems broadcasts a query in a predefined interval. For each hit the systems checks if the replying system is known and configured. If so the imaging study providing system updates the information if needed."/>
</node>
<node CREATED="1774042660910" ID="ID_459566948" MODIFIED="1794340305459" TEXT="Inventory query of registered systems">
<font NAME="Dialog" SIZE="10"/>
<node CREATED="1774042706391" ID="ID_724412161" MODIFIED="1774042958081" TEXT="The ai result consumer queries the ai system info consumer which systems are configured. The ai result consumer receives the entry list together with the information on input and output data."/>
</node>
</node>
</node>
<node CREATED="1774349438585" HGAP="58" ID="ID_1284389499" MODIFIED="1794339464315" POSITION="right" TEXT="content" VSHIFT="191">
<edge COLOR="#00ff00"/>
<node CREATED="1774040165275" HGAP="18" ID="ID_616328961" MODIFIED="1794340305225" TEXT="AI configuration record" VSHIFT="25">
<node CREATED="1774342820015" ID="ID_223230643" MODIFIED="1794340305459" TEXT="">
<node CREATED="1774040209416" ID="ID_742746181" MODIFIED="1794361308571" TEXT="Communication credentials">
<node CREATED="1774040512815" ID="ID_650604563" MODIFIED="1774040520233" TEXT="DICOM DIMSE"/>
<node CREATED="1774040520673" ID="ID_1640414625" MODIFIED="1774040524306" TEXT="DICOM Web"/>
<node CREATED="1774040527932" ID="ID_1294103156" MODIFIED="1774040531085" TEXT="Filesystem"/>
<node CREATED="1774342839961" ID="ID_1753480500" MODIFIED="1774342843899" TEXT="FHIR"/>
</node>
</node>
<node CREATED="1774040236579" ID="ID_1145463244" MODIFIED="1794340305459" TEXT="discovery">
<node CREATED="1774040258599" ID="ID_1032179955" MODIFIED="1774042596772" TEXT="Standard port and API"/>
</node>
<node CREATED="1774042492989" ID="ID_1629867817" MODIFIED="1794340305460" TEXT="Data input route">
<node CREATED="1774040537853" ID="ID_1248093520" MODIFIED="1774040548982" TEXT="push data to the ai system"/>
<node CREATED="1774040549517" ID="ID_749239063" MODIFIED="1774040557062" TEXT="pull data from the ai system"/>
</node>
<node CREATED="1774342450911" ID="ID_682123653" MODIFIED="1774342456290" TEXT="Suppl. 251"/>
<node CREATED="1774349736868" ID="ID_1311999175" MODIFIED="1774349976653" TEXT="same algorithm can be reached via different routes"/>
</node>
</node>
<node CREATED="1774350258925" HGAP="58" ID="ID_14032884" MODIFIED="1794339464316" POSITION="right" TEXT="Definitions" VSHIFT="249">
<edge COLOR="#00ffff"/>
<node CREATED="1774348936712" ID="ID_846274924" MODIFIED="1774350528250" TEXT="AI capability record"/>
<node CREATED="1774350362661" ID="ID_553059531" MODIFIED="1774350530220">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      AI configuration record
    </p>
  </body>
</html></richcontent>
</node>
</node>
<node CREATED="1791983764131" HGAP="127" ID="ID_986215517" MODIFIED="1794345408932" POSITION="left" TEXT="Additional info" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791983806106" ID="ID_1003418691" MODIFIED="1791983932440">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      If a solution supports multiple finding types with different input requirements then for each finding type a separate system is needed.
    </p>
  </body>
</html></richcontent>
</node>
</node>
<node CREATED="1774341436402" HGAP="119" ID="ID_1779798506" MODIFIED="1794345408931" POSITION="left" TEXT="System description" VSHIFT="-159">
<node CREATED="1791969998863" ID="ID_228887805" MODIFIED="1794340305225" TEXT="system">
<node CREATED="1774341209900" ID="ID_708999718" MODIFIED="1791968215791" TEXT="system / solution name"/>
<node CREATED="1774341456156" ID="ID_662218030" MODIFIED="1774341464345" TEXT="manufacturer"/>
<node CREATED="1774042434070" ID="ID_900897486" MODIFIED="1791968210792" TEXT="version"/>
<node CREATED="1791969839074" ID="ID_173418833" MODIFIED="1791969897486" TEXT="ID" VSHIFT="27"/>
</node>
<node CREATED="1791970042982" ID="ID_1508374492" MODIFIED="1794340305227" TEXT="functionality">
<node CREATED="1791985579863" HGAP="70" ID="ID_1357998919" MODIFIED="1791985663554" TEXT="modality" VSHIFT="11"/>
<node CREATED="1791967981333" HGAP="76" ID="ID_724018962" MODIFIED="1794340305460" VSHIFT="1">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      n pairs
    </p>
  </body>
</html></richcontent>
<node CREATED="1791967828074" HGAP="19" ID="ID_1659404300" MODIFIED="1794361308573" TEXT="clinical findings /features" VSHIFT="-17">
<node CREATED="1791968897400" HGAP="17" ID="ID_1456523770" MODIFIED="1794361308610" VSHIFT="13">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      coded concept
    </p>
  </body>
</html></richcontent>
<node CREATED="1791970421835" ID="ID_297030188" MODIFIED="1791970421835" TEXT="52988006 |Lesion (morphologic abnormality)|"/>
</node>
</node>
<node CREATED="1791967968282" HGAP="23" ID="ID_260512721" MODIFIED="1794361308574" TEXT="finding site" VSHIFT="-17">
<node CREATED="1791968897400" HGAP="17" ID="ID_1470871320" MODIFIED="1794361308610" VSHIFT="8">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      coded concept
    </p>
  </body>
</html></richcontent>
<node CREATED="1791970384276" ID="ID_1776534327" MODIFIED="1791970384276" TEXT="Lung (39607008, SCT)"/>
</node>
</node>
</node>
</node>
<node BACKGROUND_COLOR="#feffff" CREATED="1791968728876" ID="ID_197236308" MODIFIED="1794340305227" STYLE="fork" TEXT="description">
<node CREATED="1791968878670" HGAP="89" ID="ID_894483315" MODIFIED="1794340305460" TEXT="unstructured text" VSHIFT="33">
<node CREATED="1791970297529" ID="ID_1718155655" MODIFIED="1794361308574" TEXT="example">
<node CREATED="1791970303671" ID="ID_1027855835" MODIFIED="1791970356394" TEXT="The system marks pulmonary lesions for tumor classification"/>
</node>
</node>
</node>
</node>
<node CREATED="1791966338600" HGAP="128" ID="ID_1607956068" MODIFIED="1794345408931" POSITION="left" TEXT="Input object current" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791968299851" HGAP="25" ID="ID_429168313" MODIFIED="1791968395924" TEXT="DICOM SOP class" VSHIFT="4"/>
<node CREATED="1791966353042" HGAP="24" ID="ID_950688583" MODIFIED="1791968360687" VSHIFT="1">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      DICOM Tags must be human readable
    </p>
  </body>
</html></richcontent>
</node>
<node CREATED="1791966404783" ID="ID_319113794" MODIFIED="1794340305228" TEXT="Flat list or dependencies between DICOM attributes">
<node CREATED="1791966518621" ID="ID_600720708" MODIFIED="1794340305461" TEXT="flat">
<node CREATED="1791966822670" HGAP="29" ID="ID_681872032" MODIFIED="1794361308575" TEXT="Example" VSHIFT="-70">
<node CREATED="1791966523952" HGAP="21" ID="ID_1259014074" MODIFIED="1794361308620" VSHIFT="-36">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      modality (CT)
    </p>
    <p>
      slice thickness (0.5 - 1.0 mm)
    </p>
    <p>
      distance between sices (0.5 cm)
    </p>
    <p>
      pixel spacing (0.25 x 0.25 mm)
    </p>
    <p>
      reconstruction kernel (bone)
    </p>
    <p>
      body part examined (thoracic spine)
    </p>
  </body>
</html></richcontent>
<node CREATED="1791967753823" ID="ID_1340026949" MODIFIED="1791967769662" TEXT="is this sufficient?">
<icon BUILTIN="xmag"/>
</node>
</node>
</node>
</node>
<node CREATED="1791966838304" ID="ID_1710863004" MODIFIED="1794340305461" TEXT="nested">
<node CREATED="1791966845895" ID="ID_1926726970" MODIFIED="1794361308578" TEXT="Example">
<node CREATED="1791966851440" HGAP="66" ID="ID_1057349465" MODIFIED="1792409488245" VSHIFT="-54">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      body part (thorax)
    </p>
    <p>
      modality (CT)&#160;
    </p>
    <ul>
      <li>
        slice thickness (0.5 - 1.0 mm)
      </li>
      <li>
        distance between slices = slice thickness
      </li>
      <li>
        pixel spacing (0.25 x 0.25 mm)
      </li>
      <li>
        reconstruction kernel (bone)
      </li>
    </ul>
    <p>
      modality (MR)
    </p>
    <ul>
      <li>
        slice thickness (1.0 - 3.0 mm)
      </li>
      <li>
        distance between slices &lt;= slice thickness
      </li>
      <li>
        pixel spacing (0.25 x 0.25 mm)
      </li>
      <li>
        sequence variant (T2)
      </li>
    </ul>
    <p>
      patient age &gt; 18
    </p>
    <p>
      patient sex = f
    </p>
  </body>
</html></richcontent>
</node>
<node CREATED="1791966851440" HGAP="85" ID="ID_1195468134" MODIFIED="1792409488245" VSHIFT="123">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      body part (thorax)
    </p>
    <p>
      modality (CT)&#160;
    </p>
    <ul>
      <li>
        slice thickness (0.5 - 1.0 mm)<br />

        <ul>
          <li>
            pixel spacing (0.25 x 0.25 mm)
          </li>
        </ul>
      </li>
      <li>
        slice thickness (1.0 - 2.0 mm)

        <ul>
          <li>
            pixel spacing (0.5 x 0.5 mm)
          </li>
        </ul>
      </li>
      <li>
        reconstruction kernel (bone)
      </li>
    </ul>
    <p>
      patient age &gt; 18
    </p>
    <p>
      patient sex = f
    </p>
  </body>
</html></richcontent>
</node>
</node>
</node>
</node>
</node>
<node CREATED="1791966338600" HGAP="126" ID="ID_1129536567" MODIFIED="1794436819792" POSITION="left" TEXT="Input object prior" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791968299851" HGAP="13" ID="ID_678999532" MODIFIED="1792409378367" TEXT="DICOM SOP class" VSHIFT="-31"/>
<node CREATED="1791966353042" HGAP="53" ID="ID_92382742" MODIFIED="1792409373625" VSHIFT="-10">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      DICOM Tags must be human readable
    </p>
  </body>
</html></richcontent>
</node>
<node CREATED="1791968525514" HGAP="66" ID="ID_764024630" MODIFIED="1794340305228" TEXT="required flag" VSHIFT="1">
<node CREATED="1791968537177" ID="ID_659253477" MODIFIED="1791968546100" TEXT="mandatory"/>
<node CREATED="1791968546661" ID="ID_1638892046" MODIFIED="1791968552052" TEXT="optional"/>
<node CREATED="1791968552463" ID="ID_1400019469" MODIFIED="1791968556685" TEXT="not supported"/>
</node>
<node CREATED="1791984966439" HGAP="164" ID="ID_1115561310" MODIFIED="1794340305230" TEXT="operators" VSHIFT="101">
<node CREATED="1791985003152" ID="ID_1104790813" MODIFIED="1791985007816" TEXT="="/>
<node CREATED="1791985008391" ID="ID_1214147500" MODIFIED="1791985011603" TEXT="&lt;"/>
<node CREATED="1791985012233" ID="ID_959660737" MODIFIED="1791985013272" TEXT="&gt;"/>
<node CREATED="1791985013711" ID="ID_1793011546" MODIFIED="1791985015304" TEXT="&lt;&gt;"/>
<node CREATED="1791985021121" ID="ID_996224654" MODIFIED="1791985023528" TEXT="&lt;="/>
<node CREATED="1791985024036" ID="ID_32787498" MODIFIED="1791985027129" TEXT="&gt;="/>
<node CREATED="1791985037049" ID="ID_196120054" MODIFIED="1791985041808" TEXT="in"/>
<node CREATED="1791985121211" ID="ID_707954055" MODIFIED="1791985123344" TEXT="not"/>
<node CREATED="1791985131151" ID="ID_1210432449" MODIFIED="1791985132384" TEXT="or"/>
<node CREATED="1791985141722" ID="ID_582539668" MODIFIED="1791985143104" TEXT="and"/>
<node CREATED="1791985344050" ID="ID_1823414375" MODIFIED="1791985366481" TEXT="()[]{}"/>
</node>
<node CREATED="1791966404783" HGAP="16" ID="ID_1993333615" MODIFIED="1794340305230" TEXT="Flat list or dependencies between DICOM attributes" VSHIFT="1">
<node CREATED="1791966518621" HGAP="15" ID="ID_1385445589" MODIFIED="1794340305469" TEXT="flat" VSHIFT="82">
<node CREATED="1791966822670" ID="ID_1867278277" MODIFIED="1794361308579" TEXT="Example">
<node CREATED="1791966523952" ID="ID_896671438" MODIFIED="1794361308621">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      modality (CT)
    </p>
    <p>
      slice thickness (0.5 - 1.0 mm)
    </p>
    <p>
      distance between sices (0.5 cm)
    </p>
    <p>
      pixel spacing (0.25 x 0.25 mm)
    </p>
    <p>
      reconstruction kernel (bone)
    </p>
    <p>
      body part examined (thoracic spine)
    </p>
  </body>
</html></richcontent>
<node CREATED="1791967753823" ID="ID_274178604" MODIFIED="1791967769662" TEXT="is this sufficient?">
<icon BUILTIN="xmag"/>
</node>
</node>
</node>
</node>
<node CREATED="1791966838304" HGAP="22" ID="ID_284144288" MODIFIED="1794340305469" TEXT="nested" VSHIFT="173">
<node CREATED="1791966845895" ID="ID_1482280002" MODIFIED="1794342706803" TEXT="Example">
<node CREATED="1791966851440" HGAP="33" ID="ID_1170644062" MODIFIED="1791985752549" VSHIFT="38">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      body part (thorax)
    </p>
    <p>
      modality (CT)&#160;
    </p>
    <ul>
      <li>
        slice thickness (0.5 - 1.0 mm)
      </li>
      <li>
        distance between slices = slice thickness
      </li>
      <li>
        pixel spacing (0.25 x 0.25 mm)
      </li>
      <li>
        reconstruction kernel (bone)
      </li>
    </ul>
    <p>
      patient age &gt; 18
    </p>
    <p>
      patient sex = f
    </p>
  </body>
</html></richcontent>
</node>
<node CREATED="1791985755158" HGAP="129" ID="ID_147753604" MODIFIED="1791985833208" VSHIFT="65">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      body part (thorax)
    </p>
    <p>
      modality (MR)
    </p>
    <p>
      slice thickness (1.0 - 3.0 mm)
    </p>
    <p>
      distance between slices &lt;= slice thickness
    </p>
    <p>
      pixel spacing (0.25 x 0.25 mm)
    </p>
    <p>
      sequence variant (T2)
    </p>
    <p>
      
    </p>
    <p>
      patient age &gt; 18
    </p>
    <p>
      patient sex = f
    </p>
  </body>
</html></richcontent>
</node>
<node CREATED="1791966851440" HGAP="32" ID="ID_1890920129" MODIFIED="1794361308621" VSHIFT="135">
<richcontent TYPE="NODE"><html>
  <head>
    
  </head>
  <body>
    <p>
      body part (thorax)
    </p>
    <p>
      modality (CT)&#160;
    </p>
    <ul>
      <li>
        slice thickness (0.5 - 1.0 mm)<br />

        <ul>
          <li>
            pixel spacing (0.25 x 0.25 mm)
          </li>
        </ul>
      </li>
      <li>
        slice thickness (1.0 - 2.0 mm)

        <ul>
          <li>
            pixel spacing (0.5 x 0.5 mm)
          </li>
        </ul>
      </li>
      <li>
        reconstruction kernel (bone)
      </li>
    </ul>
    <p>
      patient age &gt; 18
    </p>
    <p>
      patient sex = f
    </p>
  </body>
</html></richcontent>
<node CREATED="1794342991312" ID="ID_1175016049" MODIFIED="1794343021253" TEXT="Category"/>
</node>
</node>
</node>
</node>
</node>
<node CREATED="1794340255752" HGAP="324" ID="ID_1370677717" MODIFIED="1794345408932" POSITION="left" TEXT="Input categories" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1794340297988" ID="ID_1975850700" MODIFIED="1794340736992" TEXT="1">
<node CREATED="1794340299905" ID="ID_27153718" MODIFIED="1794340301830" TEXT="SOP"/>
<node CREATED="1794340467603" ID="ID_1508207812" MODIFIED="1794340473277" TEXT="sex"/>
<node CREATED="1794340475729" ID="ID_856329232" MODIFIED="1794340477481" TEXT="age"/>
<node CREATED="1794341679812" ID="ID_1486831802" MODIFIED="1794341682971" TEXT="..."/>
<node CREATED="1794340312051" ID="ID_1332109223" MODIFIED="1794340597741" TEXT="Anatomic">
<node CREATED="1794340319722" ID="ID_1779031527" MODIFIED="1794340321618" TEXT="region"/>
<node CREATED="1794340324606" ID="ID_1741285958" MODIFIED="1794340332548" TEXT="body part examined"/>
</node>
<node CREATED="1794340700551" HGAP="28" ID="ID_1148041084" MODIFIED="1794340729221" TEXT="technical factors" VSHIFT="29">
<node CREATED="1794340689045" ID="ID_1381210471" MODIFIED="1794340698986" TEXT="slice thickness"/>
<node CREATED="1794340719834" ID="ID_1453028338" MODIFIED="1794340725847" TEXT="pixel spacing"/>
<node CREATED="1794341671446" ID="ID_1182504143" MODIFIED="1794341673352" TEXT="...."/>
</node>
<node CREATED="1794341067574" HGAP="27" ID="ID_1462967092" MODIFIED="1794341232450" TEXT="baseline image requirements" VSHIFT="35">
<node CREATED="1794341220557" ID="ID_822301783" MODIFIED="1794341225502" TEXT="applying them">
<node CREATED="1794340876186" HGAP="24" ID="ID_1111260304" MODIFIED="1794341240384" TEXT="baseline image provider filters" VSHIFT="3"/>
</node>
</node>
</node>
<node CREATED="1794340337757" HGAP="27" ID="ID_1098108479" MODIFIED="1794340395212" TEXT="2" VSHIFT="25">
<node CREATED="1794340934310" HGAP="49" ID="ID_1788756551" MODIFIED="1794340948126" TEXT="data points" VSHIFT="-1">
<node CREATED="1794340418312" HGAP="21" ID="ID_1769086745" MODIFIED="1794340430023" TEXT="contrast presence" VSHIFT="13"/>
<node CREATED="1794341693632" ID="ID_1056581954" MODIFIED="1794341695381" TEXT="..."/>
</node>
<node CREATED="1794340904721" HGAP="29" ID="ID_1254047940" MODIFIED="1794341497012" TEXT="optional requirements" VSHIFT="50">
<node BACKGROUND_COLOR="#fefb00" CREATED="1794341501001" HGAP="68" ID="ID_1908214283" MODIFIED="1794341559713" TEXT="need to explained in the concept section" VSHIFT="-5"/>
</node>
</node>
<node CREATED="1794340339382" HGAP="22" ID="ID_1514338445" MODIFIED="1794340392211" TEXT="3" VSHIFT="60">
<node CREATED="1794340340864" ID="ID_1605596333" MODIFIED="1794340354606" TEXT="finegrain the anatomic content"/>
<node CREATED="1794340892296" HGAP="23" ID="ID_65147891" MODIFIED="1794341346528" TEXT="algorithm filters client side requirements" VSHIFT="21"/>
</node>
</node>
<node CREATED="1791967783089" HGAP="100" ID="ID_1851968336" MODIFIED="1794345408931" POSITION="left" TEXT="Output object" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791967818327" HGAP="19" ID="ID_821200963" MODIFIED="1791967865570" TEXT="DICOM IOD" VSHIFT="-29"/>
<node CREATED="1791969022440" ID="ID_622125345" MODIFIED="1791969030910" TEXT="DICOM TID"/>
</node>
<node CREATED="1791969173860" HGAP="77" ID="ID_1618374880" MODIFIED="1794345408931" POSITION="left" TEXT="configuration" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791969190866" ID="ID_1457501209" MODIFIED="1794340305231" TEXT="endpoint">
<node CREATED="1791969210017" ID="ID_139266052" MODIFIED="1791969216074" TEXT="DIMSE"/>
<node CREATED="1791969216416" ID="ID_747028731" MODIFIED="1791969227473" TEXT="DCM Web"/>
<node CREATED="1791969856053" HGAP="31" ID="ID_231274740" MODIFIED="1791984289993" TEXT="ID" VSHIFT="17"/>
</node>
</node>
<node CREATED="1791983199082" HGAP="50" ID="ID_398864155" MODIFIED="1794345408932" POSITION="left" TEXT="UseCase" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791983206411" ID="ID_1224166154" MODIFIED="1794340305231" TEXT="Query/Retrieve AI Property Record">
<node CREATED="1791983218140" ID="ID_1285429847" MODIFIED="1791983233950" TEXT="check if that is correct in FHIR"/>
<node CREATED="1791983239935" ID="ID_675234078" MODIFIED="1791983251557" TEXT="transaction # depends on that"/>
</node>
</node>
<node CREATED="1791984011894" HGAP="3" ID="ID_477627939" MODIFIED="1794345408933" POSITION="left" TEXT="FHIR" VSHIFT="-159">
<edge COLOR="#ff0000"/>
<node CREATED="1791984017089" ID="ID_755034871" MODIFIED="1791984675656" TEXT="DeviceDefinition" VSHIFT="-21"/>
<node CREATED="1791984088360" ID="ID_1602964667" MODIFIED="1791984675656" TEXT="Device" VSHIFT="-21"/>
<node CREATED="1791984054952" ID="ID_659577271" MODIFIED="1791984675656" TEXT="Digital Provenance" VSHIFT="-21"/>
<node CREATED="1791984160140" HGAP="81" ID="ID_606592023" MODIFIED="1791984681371" TEXT="Capability Statement" VSHIFT="-9"/>
<node CREATED="1791984210915" ID="ID_1176321171" MODIFIED="1791984217866" TEXT="How to do the extentions"/>
<node CREATED="1791984308773" ID="ID_352849299" MODIFIED="1791984339396" TEXT="Which transactions are FHIR compatible/like"/>
</node>
<node CREATED="1791984393612" HGAP="-22" ID="ID_1080546235" MODIFIED="1794345408932" POSITION="left" TEXT="Description of the derived use cases" VSHIFT="-159">
<edge COLOR="#ff0000"/>
</node>
<node CREATED="1791984536649" HGAP="-43" ID="ID_14907941" MODIFIED="1794422527006" POSITION="left" TEXT="No version management if no update/withdraw mechanism" VSHIFT="-140">
<edge COLOR="#ff0000"/>
</node>
<node CREATED="1794345372037" HGAP="-60" ID="ID_1192007683" LINK="https://aicentral.org" MODIFIED="1794422530698" POSITION="left" TEXT="aicentral.org" VSHIFT="88">
<edge COLOR="#ff0000"/>
</node>
<node CREATED="1794346446550" HGAP="-78" ID="ID_84696264" LINK="https://hl7.org/fhir/R4/questionnaire.html" MODIFIED="1794422530697" POSITION="left" TEXT="https://hl7.org/fhir/R4/questionnaire.html" VSHIFT="110">
<edge COLOR="#ff0000"/>
</node>
</node>
</map>
