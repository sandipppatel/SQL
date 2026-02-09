  
   CREATE PROCEDURE [dbo].[Beta_usp_Get_CRA_EmailTemplate]             
-- Author  : Haresh Kyada            
-- CreatedOn : 11/13/2018            
-- Description : Selection all details with email template...............                
-- Parameters : EXEC  [dbo].[Beta_usp_Get_CRA_EmailTemplate] 1,27645375,12464,1,0             
            
--Updated : 20/7/2020            
-- desc : change in #Rate#,replace bill rate payrate value with salary value for job type permanent.            
--  SrNo Updated Date  Updated By    Desc            
-- 1  07-July-2023  Sandip patel   Replace Name with @CandidateName instead of firstname. in 345 client            
-- 2  23 AUG 2023   Shailesh Desai   Revert Changes CAB ID 9785 Given By Stack Holder            
-- 3  07 FEB 2023   Shailesh Desai   CAB ID 10202 Given Link for Question for Boeing Client          
-- 4  06 SEPT 2024  Srishti Gaur  CABID:10788 Added a CRA link for Travelers Client        
-- 5  11 NOV 2024 Haresh Kyada remove company specific currency code and add job specific based on country id        
      
@CompanyID TINYINT = 0            
,@SelectionID INT = 0            
,@UserID INT=0           
,@ClientAccountTypeID INT =0          
,@FromPiepline BIT=0            
AS            
BEGIN            
    BEGIN TRY            
        SET NOCOUNT ON            
              
        DECLARE @currency Nvarchar(20) = '$';   
              
        --remove compnay wise add based on countryid on requirement -- HARESH KYADA        
        SELECT @currency=ISNULL(CM.CurrencySymbol,'$') from Selection S WITH(NOLOCK)         
        INNER JOIN RequirementMAster RM WITH(NOLOCK)        
        ON RM.RequirementID=S.RequirementID        
        INNER JOIN CurrencyMaster CM WITH(NOLOCK)        
        ON CM.CountryID=RM.CountryID        
        WHERE SelectionID=@SelectionID             
            
        SET @currency = ISNULL(@currency,'$');         
      
        DECLARE @ParentCompanyID INT=1
        SELECT @ParentCompanyID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.ParentCompany' 
        --=====CHECK CHECK CRA FROM OLD SOURCE PROS OR NEW             
        DECLARE @CRAFromPage VARCHAR(5)            
        SELECT @CRAFromPage=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@ParentCompanyID AND KeyText='CRA.FromPage'            
              
        DECLARE @BoeingClientID varchar(50) = null            
        SELECT @BoeingClientID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@ParentCompanyID AND KeyText='BoeingClientID'             
            
        DECLARE @SiteUrl VARCHAR(500)=NULL,@OldMethod VARCHAR(10)=NULL,@ClientURL VARCHAR(500)=NULL            
        DECLARE @ActionName VARCHAR(50)='Acknowledge/cra?sp=';            
            
        ---========== SET Right To Represent Url================================            
        IF (@CRAFromPage='false')            
        BEGIN            
            DECLARE @TalonAccount INT            
            SELECT @TalonAccount=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@ParentCompanyID AND KeyText='Client.AccountType.Talon'            
            IF @ClientAccountTypeID=@TalonAccount            
            BEGIN            
                SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@ParentCompanyID AND KeyText='SiteURL.CRA.Talon'               
            END            
            ELSE            
            BEGIN            
                SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@ParentCompanyID AND KeyText='SiteURL.CRA.Rangam'            
            END            
        END            
        --SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@ParentCompanyID AND KeyText='SiteURL.CRA'            
        --===========End of Get URL fro RTR=========================================================================            
              
        --==============USER INFORMATION ===========================            
        DECLARE @FromEmailID INT=0            
        DECLARE @Ext VARCHAR(5)=NULL            
        DECLARE @CurrentUserEmail VARCHAR(255)=NULL            
        DECLARE @CurrentUserName VARCHAR(50)=''            
        DECLARE @LoginUserEmail VARCHAR(50)=''            
        DECLARE @UserCellNo VARCHAR(20)=NULL            
        DECLARE @UserWorkPhone VARCHAR(20)=NULL            
        --SELECT             
        -- @Ext=Extension            
        -- ,@FromEmailID=FM.FromEmailID            
        -- ,@CurrentUserEmail=FM.Email            
        -- ,@CurrentUserName=UM.DisplayUserName             
        -- ,@LoginUserEmail=um.UserEmail            
        -- ,@UserCellNo=um.CellPhone            
        --FROM UserMaster UM WITH(NOLOCK)            
        --INNER JOIN UserCompanyTxn uct WITH(NOLOCK)            
        -- ON uct.UserID=um.UserID             
        --INNER JOIN FromEmailMaster FM WITH(NOLOCK)            
        -- ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1                
        --WHERE UM.UserID=@UserID             
        -- AND uct.ClientAccountTypeID=@ClientAccountTypeID             
        -- AND UCT.CompanyID=@CompanyID            
        IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL            
        BEGIN            
            DROP TABLE #UserTemp;            
        END;            
            
        CREATE TABLE #UserTemp            
        (    
            Extension VARCHAR(5),            
            FromEmailID INT,            
            CurrentUserEmail VARCHAR(255),            
            CurrentUserName VARCHAR(50),            
            LoginUserEmail VARCHAR(50),            
            UserCellNo VARCHAR(20),            
            UserWorkPhone VARCHAR(20),            
        )            
            
              
            
        INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID             
            
        SELECT             
        @Ext=Extension            
        ,@FromEmailID=FromEmailID            
        ,@CurrentUserEmail=CurrentUserEmail            
        ,@CurrentUserName=CurrentUserName             
        ,@LoginUserEmail=LoginUserEmail            
        ,@UserCellNo=UserCellNo            
        ,@UserWorkPhone=UserWorkPhone            
        FROM #UserTemp            
               
              
              
        --==============END OF USER INFO ===========================            
        --====variable declare--==============================            
        DECLARE @CandidateName VARCHAR(100)            
        DECLARE @FirstName VARCHAR(100)            
        DECLARE @JobCode VARCHAR(100)            
        DECLARE @JobTitle VARCHAR(100)            
        DECLARE @Rate VARCHAR(100)            
        DECLARE @Distance VARCHAR(100)            
        DECLARE @Duration VARCHAR(100)            
        DECLARE @ShiftTime VARCHAR(500)            
        DECLARE @Hours VARCHAR(250)            
        DECLARE @JobType VARCHAR(100)            
        DECLARE @ContractType VARCHAR(150)            
        DECLARE @JobTypeID VARCHAR(100)            
              
        DECLARE @JobLocation VARCHAR(100)            
        DECLARE @DrugTest VARCHAR(100)            
        DECLARE @ClientName VARCHAR(100)            
        DECLARE @ClientAccount VARCHAR(100)            
        DECLARE @JobDesc VARCHAR(MAX)            
        DECLARE @IsPipelineRequirement BIT            
        DECLARE @Template NVARCHAR(MAX)=NULL            
            
        DECLARE @ClientID INT            
        DECLARE @ProspectiveID INT            
        DECLARE @VendorID INT=NULL            
        DECLARE @AccountManager VARCHAR(50)=NULL            
        --====================================================            
            
        --================Set Varibale ===========================            
            
        Select  @FirstName= dbo.fnConvert_TitleCase(cm.FirstName)            
        ,@CandidateName=dbo.fnConvert_TitleCase(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''))            
        ,@IsPipelineRequirement=case when EXISTS(Select 1 from RequirementPipelineTxn  WITH(NOLOCK)            
        WHERE PipeLinedRequirementID=rm.RequirementID)            
        then 1 else 0 end             
        ,@JobCode=CASE WHEN clm.ClientID in (217) THEN rm.RequirementCode ELSE isnull(CASE WHEN rm.ClientJobCode IS NULL THEN  rm.RequirementCode ELSE rm.ClientJobCode END,'') END            
        ,@JobDesc=isnull(rm.RequirementJobDescription,'')            
        ,@Duration=isnull(rm.RequirementDuration,'')             
        ,@ContractType=            
        CASE WHEN SS.ActionID =2 THEN  ----WHEN GENERATE EMAIL ON PROSPECTIVE LEVEL DEISPLAY CONTRACT TYPE FROM PRSPECTIVE            
            (SELECT ctm.ContractTypeText             
            FROM ContractTypeMaster CTM with(nolock)            
            INNER JOIN  MultipleSelection ms with(nolock) on ms.SelectionID=SS.SelectionID            
            INNER JOIN   ProspectiveTXN pTxn with(nolock) on pTxn.MultipleSelectionID=ms.MultipleSelectionID            
            INNER JOIN   ProspectiveMaster PM with(nolock) on PM.ProspectiveID=pTxn.ProspectiveID            
            WHERE CTM.ContractTypeID=PM.ContractTypeID)             
        ELSE            
            STUFF((SELECT ', ' +  ctm.ContractTypeText            
            FROM RequirementContractTypeTxn rct            
            inner join ContractTypeMaster ctm on ctm.ContractTypeID=rct.ContractTypeID            
            WHERE rct.RequirementID = rm.RequirementID            
            FOR XML PATH(''), TYPE)            
            .value('.','NVARCHAR(MAX)'),1,2,' ') --as 'RequirementContractType'            
        END            
        ,@JobLocation=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSE ram.BaseAddress END            
        ,@Hours=STUFF((SELECT ', ' +  str(rct.RequirementHoursPerWeek)            
            FROM RequirementShiftTimings rct            
            WHERE rct.RequirementID = rm.RequirementID            
            FOR XML PATH(''), TYPE)            
            .value('.','NVARCHAR(MAX)'),1,2,' ')             
        ,@ShiftTime=STUFF((SELECT ', ' +  rct.RequirementShiftTimingFrom + ' - '+rct.RequirementShiftTimingTo            
            FROM RequirementShiftTimings rct            
            WHERE rct.RequirementID = rm.RequirementID            
            FOR XML PATH(''), TYPE)            
            .value('.','NVARCHAR(MAX)'),1,2,' ')             
        ,@JobType=isnull(jtm.JobTypeText,'')            
        ,@JobTypeID=jtm.JobTypeID            
        ,@JobTitle=CASE WHEN clm.ClientID <> 371 THEN isnull(jtlm.JobTitleText,'') ELSE isnull(CASE WHEN rm.ClientJobTitle IS NULL THEN isnull(jtlm.JobTitleText,'')  ELSE rm.ClientJobTitle END,'') END             
        ,@ClientName=isnull(clm.ClientName,'')            
        ,@ClientAccount=CAT.ClientAccountName            
        ,@ClientID=clm.ClientID            
        ,@Rate= isnull(convert(varchar(50),sm.Amount) + '/' + ptm.PayRateTypeText,'')            
        ,@Distance=isnull(str(sm.ProspectiveDistanceInMiles),'')            
        ,@ProspectiveID=STX.ProspectiveID            
        ,@VendorID=PVM.VendorID            
        ,@AccountManager=ISNULL(UMAM.DisplayUserName,'')            
        FROM Selection s WITH(NOLOCK)            
        INNER  JOIN SingleSelection ss WITH(NOLOCK)            
        ON ss.SelectionID=s.SelectionID            
        INNER JOIN CandidateMaster cm WITH(NOLOCK)             
        ON cm.CandidateID=s.CandidateID            
              
        INNER JOIN RequirementMaster rm WITH(NOLOCK)             
        ON rm.RequirementID=s.RequirementID            
        LEFT OUTER JOIN RequirementLocation rl WITH(NOLOCK)             
        ON rl.RequirementID=rm.RequirementID            
        LEFT OUTER JOIN Beta_vw_AddressDetail ram WITH(NOLOCK)             
        ON ram.AddressID=rl.AddressID            
              
        INNER JOIN ClientMaster clm WITH(NOLOCK)             
        ON rm.ClientID=clm.ClientID            
        LEFT OUTER JOIN ClientAddressTxn catxn WITH(NOLOCK)             
        ON catxn.ClientID=clm.ClientID            
        LEFT OUTER JOIN Beta_vw_AddressDetail clam WITH(NOLOCK)             
        ON clam.AddressID=catxn.AddressID            
        LEFT JOIN ClientAccountType CAT WITH(NOLOCK)             
        ON CAT.ClientAccountTypeID=CLM.ClientAccountTypeID              
            
        LEFT OUTER JOIN JobTypeMaster jtm WITH(NOLOCK)             
        ON rm.JobTypeID=jtm.JobTypeID            
        LEFT OUTER JOIN JobTitleMaster jtlm WITH(NOLOCK)             
        ON jtlm.JobTitleID=rm.JobTitleID              
        LEFT OUTER JOIN RequirementDates rd WITH(NOLOCK)             
        ON rd.RequirementID=rm.RequirementID            
            
        LEFT OUTER JOIN RequirementUserTxn rut WITH(NOLOCK)             
        ON rm.RequirementID=rut.RequirementID            
        LEFT JOIN UserMaster UMAM WITH(NOLOCK) ON UMAM.UserID=rut.AccountManager            
        LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK)             
        ON MS.SelectionID = s.SelectionID and MS.ActionTaken=2            
        LEFT OUTER JOIN ProspectiveTXN STX WITH(NOLOCK)             
        ON STX.MultipleSelectionID = MS.MultipleSelectionID            
        LEFT OUTER JOIN ProspectiveMaster SM WITH(NOLOCK)             
        ON SM.ProspectiveID = STX.ProspectiveID              
        LEFT OUTER JOIN PayRateTypeMaster PTM WITH(NOLOCK)             
        ON PTM.PayRateTypeID = SM.PayRateID            
        LEFT OUTER JOIN ProspectiveVendor PVM WITH(NOLOCK)             
        ON PVM.ProspectiveID = STX.ProspectiveID              
        WHERE s.CompanyID=@CompanyID             
        AND s.SelectionID=@SelectionID             
            
              
            
        --=============SET Email Template========================            
        IF @ClientAccountTypeID=2            
        BEGIN            
            IF (@FromPiepline=1)            
            BEGIN            
                SELECT @Template=ViewContent            
                FROM ViewMaster WITH (NOLOCK)             
                WHERE ViewPath='/views/MailTemplate/talonPipelineSubmissionEmail.cshtml' AND CompanyID=@ParentCompanyID                 
            END            
            ELSE IF @IsPipelineRequirement=1            
            BEGIN            
                SELECT @Template=ViewContent            
                FROM ViewMaster WITH (NOLOCK)             
                WHERE ViewPath='/views/MailTemplate/talonSubmissionEmailForPipelineReq.cshtml' AND CompanyID=@ParentCompanyID                 
            END            
            ELSE             
            BEGIN                 
                SELECT @Template=ViewContent            
                FROM ViewMaster WITH (NOLOCK)             
                WHERE ViewPath='/views/MailTemplate/talonsubmissionEmail.cshtml' AND CompanyID=@ParentCompanyID                 
            END            
        END            
        ELSE             
            BEGIN            
            IF (@FromPiepline=1)            
            BEGIN            
                SELECT @Template=ViewContent            
                FROM ViewMaster WITH (NOLOCK)            
                WHERE ViewPath='/views/MailTemplate/PipelineSubmissionEmail.cshtml' AND CompanyID=@ParentCompanyID                 
            END            
            ELSE IF @IsPipelineRequirement=1            
            BEGIN            
                SELECT @Template=ViewContent            
                FROM ViewMaster WITH (NOLOCK)             
                WHERE ViewPath='/views/MailTemplate/SubmissionEmailForPipelineReq.cshtml' AND CompanyID=@ParentCompanyID                 
            END            
            ELSE             
            BEGIN                 
                SELECT @Template=ViewContent            
                FROM ViewMaster WITH (NOLOCK)             
                WHERE ViewPath='/views/MailTemplate/submissionEmail.cshtml'  AND CompanyID=@ParentCompanyID                
            END            
        END            
              
  IF @ClientID= 234--//Commonwealth PA            
   BEGIN            
    SET @ActionName = 'Acknowledge/commonwealthpa?sp=';            
    DECLARE @CommonwealthCRA VARCHAR(MAX)            
    SELECT @CommonwealthCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/COPCRA.cshtml' AND CompanyID=@ParentCompanyID            
      --COPCRA            
    SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#CandidateName#',ISNULL(@CandidateName,''));            
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#RequirementCode#',REPLACE(ISNULL(@JobCode,''),'SPO-CPA-',''));            
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#JobTitle#', ISNULL(@JobTitle,''));            
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#Duration#', ISNULL(@Duration,''));            
            
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@CommonwealthCRA,@CompanyID            
              
                
   END            
  ELSE IF @ClientID=29 -- Cleint - FRONTIER COMMUNICATIONS            
   BEGIN            
    SET @ActionName = 'Acknowledge/frontier?sp=';            
   END            
  ELSE IF @ClientID=256 -- Cleint - JNJ IRELAND            
   BEGIN            
    SELECT @CommonwealthCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/JNJ.cshtml' AND CompanyID=@ParentCompanyID            
                 
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#CandidateName#',ISNULL(@FirstName,''));            
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#ClientJobCode#',ISNULL(@JobCode,''));            
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#JobTitle#', ISNULL(@JobTitle,''));            
    SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#ClientName#', ISNULL(@ClientName,''));          
                SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#AccountManagerName#', ISNULL(@AccountManager,''));            
    SET @CommonwealthCRA = REPLACE(@CommonwealthCRA,'#SupplierCompanyName#', ISNULL(@ClientName,''));            
                
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@CommonwealthCRA,@CompanyID            
    SET @ActionName = 'Acknowledge/consent?sp=';            
   END            
  ELSE IF @ClientID= 270--//Intel            
   BEGIN            
    SET @ActionName = 'Acknowledge/intel?sp=';            
    DECLARE @IntelCRA VARCHAR(MAX)            
    SELECT @IntelCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/INTELCRA.cshtml' AND CompanyID=@ParentCompanyID            
      --INTEL            
    SET @IntelCRA = REPLACE(@IntelCRA,'#CandidateName#',ISNULL(@FirstName,''));            
                SET @IntelCRA = REPLACE(@IntelCRA,'#RequirementCode#',ISNULL(@JobCode,''));            
                SET @IntelCRA = REPLACE(@IntelCRA,'#JobTitle#', ISNULL(@JobTitle,''));                
    SET @IntelCRA = REPLACE(@IntelCRA,'#SupplierCompanyName#', ISNULL(@ClientName,''));                
            
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@IntelCRA,@CompanyID              
                
   END            
  ELSE IF @ClientID= 345--//John Deere            
   BEGIN            
    SET @ActionName = 'Acknowledge/johndeere?sp=';            
    DECLARE @JohnDeereCRA VARCHAR(MAX)            
    SELECT @JohnDeereCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/JohnDeereCRA.cshtml' AND CompanyID=@ParentCompanyID            
      --INTEL            
    SET @JohnDeereCRA = REPLACE(@JohnDeereCRA,'#CandidateName#',ISNULL(@CandidateName,''));            
                SET @JohnDeereCRA = REPLACE(@JohnDeereCRA,'#RequirementCode#',ISNULL(@JobCode,''));            
                SET @JohnDeereCRA = REPLACE(@JohnDeereCRA,'#JobTitle#', ISNULL(@JobTitle,''));                
    SET @JohnDeereCRA = REPLACE(@JohnDeereCRA,'#SupplierCompanyName#', ISNULL(@ClientAccount,''));                
            
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@JohnDeereCRA,@CompanyID              
                
   END            
  ELSE IF @ClientID= 191--//Abbvie            
   BEGIN            
    SET @ActionName = 'Acknowledge/abbvie?sp=';            
    DECLARE @AbbvieCRA VARCHAR(MAX)            
    SELECT @AbbvieCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/AbbvieCRA.cshtml' AND CompanyID=@ParentCompanyID            
      --Abbvie            
    SET @AbbvieCRA = REPLACE(@AbbvieCRA,'#CandidateName#',ISNULL(@CandidateName,''));            
                SET @AbbvieCRA = REPLACE(@AbbvieCRA,'#RequirementCode#',ISNULL(@JobCode,''));            
                SET @AbbvieCRA = REPLACE(@AbbvieCRA,'#JobTitle#', ISNULL(@JobTitle,''));                
    SET @AbbvieCRA = REPLACE(@AbbvieCRA,'#SupplierCompanyName#', ISNULL(@ClientAccount,''));                
            
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@AbbvieCRA,@CompanyID              
                
   END            
   ---------------------------------------------------------------          
     ELSE IF @ClientID= 371  --//Traveler   --CABID:10788        
   BEGIN            
    SET @ActionName = 'Acknowledge/TravellerTeamProgram?sp=';            
    DECLARE @TTPCRA VARCHAR(MAX)            
    SELECT @TTPCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/TTRCRA.cshtml' AND CompanyID=@ParentCompanyID            
      --traveller            
    SET @TTPCRA = REPLACE(@TTPCRA,'#CandidateName#',ISNULL(@CandidateName,''));            
                SET @TTPCRA = REPLACE(@TTPCRA,'#RequirementCode#',ISNULL(@JobCode,''));            
                SET @TTPCRA = REPLACE(@TTPCRA,'#JobTitle#', ISNULL(@JobTitle,''));                
    SET @TTPCRA = REPLACE(@TTPCRA,'#SupplierCompanyName#', ISNULL(@ClientAccount,''));                
            
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@TTPCRA,@CompanyID              
                
   END            
  ------------------------------------------------------------------          
  ELSE IF @ClientID= 289--//Procter & Gamble //255 on production            
   BEGIN            
    SET @ActionName = 'Acknowledge/ProcterGamble?sp=';            
    DECLARE @ProcterGambleCRA VARCHAR(MAX)            
    SELECT @ProcterGambleCRA=ViewContent            
      FROM ViewMaster WITH (NOLOCK)             
      WHERE ViewPath='/Views/MailTemplate/PontoonRTR.cshtml' AND CompanyID=@ParentCompanyID            
      --INTEL            
    SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#Company#',ISNULL('Rangam Consultants Inc',''));            
    SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#FullName#',ISNULL(@CandidateName,''));            
                SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#RequirementCode#',ISNULL(@JobCode,''));            
                SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#JobTitle#', ISNULL(@JobTitle,''));                
    SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#Location#', ISNULL(@JobLocation,''));                
    SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#Recruiter#', ISNULL(@CurrentUserName,''));                
    SET @ProcterGambleCRA = REPLACE(@ProcterGambleCRA,'#timeframe#',ISNULL(@Duration,''));            
            
                INSERT INTO CandidateCRA(SelectionID,FileContent,CompanyID)            
    SELECT @SelectionID,@ProcterGambleCRA,@CompanyID              
                
   END            
  --============SET URL ENCODED WITH CRA LINK==========================                    
  DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL            
  SET @qs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))            
  SET @qs = @qs + '&pID=' +LTRIM(RTRIM(STR(@ProspectiveID)))            
              
  IF (@VendorID IS NOT NULL AND @VendorID>0)            
   BEGIN            
    SET @qs = @qs + '&vID=' + LTRIM(RTRIM(STR(@VendorID)));            
   END            
  --SET @qs = @qs + '&vID=' + ltrim(rtrim(str(3)));            
              
  --SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))            
  --SELECT @encoded=[dbo].[AESEncrypt](@qs)            
  SELECT @encoded=dbo.UrlEncode([dbo].AESEncrypt(@qs))            
                
  SET @ClientURL = @SiteUrl+'Acknowledge/ConflictOfInterestQuestionnaire?sp='+@encoded            
            
  SET @SiteUrl=@SiteUrl+@ActionName+@encoded            
            
              
                    
               
  IF @Template IS NOT NULL            
   BEGIN            
    --replace CRA link            
    IF (@CRAFromPage='false')            
     BEGIN            
      SET @Template = Replace(@Template,'#CRAPageLink#',isnull(@SiteUrl,''));            
     END            
      
    IF @ContractType<>''            
     BEGIN            
      SET @ContractType=@ContractType + ' On '            
     END            
                
    SET @Template = Replace(@Template,'#JobCode#',isnull(@JobCode,''));            
                SET @Template = Replace(@Template,'#RequirementCode#',isnull(@JobCode,''));            
                SET @Template = Replace(@Template,'#JobTitle#', isnull(@JobTitle,''));            
    IF(@Duration IS NOT NULL)            
    BEGIN            
     IF ISNUMERIC(@Duration)=1            
      BEGIN            
       SET @Template=REPLACE(@Template,'#Duration#', @Duration + ' Months');            
      END            
     ELSE            
      BEGIN            
       SET @Template = Replace(@Template,'#Duration#', isnull(@Duration,''));            
      END            
    END            
                            
                
             
    --change sweta rana - 20/7/2020 - salary replacement for jobtype permanen            
    SET @Template = Replace(@Template,'#Rate#', CASE WHEN @JobTypeID=5 THEN '<b>Salary :</b>'+ @currency + isnull(@Rate,'') ELSE '<b>Rate :</b>'+@currency+ isnull(@Rate,'') END);            
    SET @Template = Replace(@Template,'#Distance#', isnull(@Distance,''));            
    SET @Template = Replace(@Template,'#ShiftTime#', isnull(@ShiftTime,''));            
    SET @Template = Replace(@Template,'#JobType#', isnull(@ContractType,'') +' '+ @JobType );            
    SET @Template = Replace(@Template,'#Hours#', isnull(@Hours,''));            
    SET @Template = Replace(@Template,'#JobLocation#', isnull(@JobLocation,''));            
    SET @Template = Replace(@Template,'#ClientName#', isnull(@ClientName,''));            
    SET @Template = Replace(@Template,'#JobDescription#', isnull(@JobDesc,''));            
    SET @Template = Replace(@Template,'#JobLocation#', isnull(@JobLocation,''));            
    SET @Template = Replace(@Template,'#CandidateName#', isnull(@FirstName,''));            
            
                
    -- Revert Changes CAB ID 9785 Given By Stack Holder On 23 Aug 2023 Shailesh Desai            
    ---=====================Start========            
    --IF @ClientID = 249            
    --BEGIN            
    -- SET @Template = Replace(@Template,'#AttachmentText#', 'Kindly complete the attached document and return it to us for the subsequent steps.');            
    --END            
    --ELSE            
    --BEGIN            
    -- SET @Template = Replace(@Template,'#AttachmentText#', '');            
    --END            
    ---------==========END======--            
    SET @Template = Replace(@Template,'#AttachmentText#', '');            
            
    --Added By Shailesh Desai for Sent Question Link Client Base ON 07 Feb 2024            
    Declare @QuestionText Varchar(500);            
    DECLARE @IDs TABLE (ID INT)            
    INSERT INTO @IDs (ID)            
    SELECT CAST(Item AS INT)            
    FROM dbo.fn_SplitString(@BoeingClientID, ',')            
            
    IF EXISTS (SELECT 1 FROM @IDs WHERE ID = @ClientID)            
    BEGIN             
     SET @QuestionText = 'Please <a href="'+ @ClientURL +'" target="_blank">Click here</a> to Conflict of Interest Questionnaire and Follow the Candidate Instructions within it.'            
     SET @Template = Replace(@Template,'#ClientQuestionURL#', @QuestionText);            
    END            
    Else            
    BEGIN            
     SET @Template = Replace(@Template,'#ClientQuestionURL#', '');            
    END            
            
    --====== USER SIGNATURE ==========            
    SET @Template=REPLACE(@Template,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))            
    SET @Template=REPLACE(@Template,'#UserEmail#',ISNULL(@CurrentUserEmail,''))            
    SET @Template=REPLACE(@Template,'#UserName#',ISNULL(@CurrentUserName,''))            
    --SET @Template=REPLACE(@Template,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))            
    SET @Template=REPLACE(@Template,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone != '908-704-8843' THEN '<b>Direct Phone : </b>'+@UserWorkPhone ELSE '' END)            
    --====== END OF USER SIGNATURE ==========            
   END            
              
  SELECT S.SelectionID            
   ,RM.ClientID             
   ,EmailSubject='Submission Confirmation : '+ @JobCode + ' ' + @JobTitle            
   ,EmailBody=@Template            
   ,sm.ProspectiveID            
   ,pvm.VendorID            
   ,EmailTo=cm.Email            
   ,s.CandidateID            
   ,s.SelectionID            
   ,s.RequirementID            
   ,FromEmailID=@FromEmailID            
   ,FromEmail=@CurrentUserEmail            
   FROM Selection s WITH(NOLOCK)            
   INNER JOIN SingleSelection ss with(nolock) on ss.SelectionID=s.SelectionID            
   INNER JOIN CandidateMaster cm with(nolock) on cm.CandidateID=s.CandidateID            
   INNER JOIN RequirementMaster rm with(nolock) on rm.RequirementID=s.RequirementID            
   LEFT OUTER JOIN ClientMaster clm with(nolock) on rm.ClientID=clm.ClientID            
   LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = s.SelectionID and MS.ActionTaken=2            
   LEFT OUTER JOIN ProspectiveTXN STX WITH(NOLOCK) ON STX.MultipleSelectionID = MS.MultipleSelectionID            
   LEFT OUTER JOIN ProspectiveMaster SM WITH(NOLOCK) ON SM.ProspectiveID = STX.ProspectiveID              
   LEFT OUTER JOIN ProspectiveVendor PVM WITH(NOLOCK) ON PVM.ProspectiveID = STX.ProspectiveID              
              
  WHERE s.CompanyID=@CompanyID             
   AND s.SelectionID=@SelectionID            
   DROP TABLE #UserTemp;            
  SET NOCOUNT OFF            
END TRY            
            
 BEGIN CATCH            
 EXEC uspErrorHandling            
 END CATCH;            
END

GO

