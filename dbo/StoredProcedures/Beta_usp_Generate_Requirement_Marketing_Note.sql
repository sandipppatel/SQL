      
CREATE PROCEDURE [dbo].[Beta_usp_Generate_Requirement_Marketing_Note]                                      
--=================================================================                                      
  --Author  : Haresh Kyada                                      
  --Created ON. : 10/10/2017                                      
  --Parameter  : exec [Beta_usp_Generate_Requirement_Marketing_Note] @CompanyID=1,@ViewID=35,@RequirementID = 46103,@SkillSet =NULL                                      
                                      
  -- Modified By Sweta rana                                       
  -- Job code -- For Motorola i.e ClientID=217 Jobcode= RequirementCode(Jobcode not Client JobCode)                                      
  --Update By : Shailesh Desai On 08 June 2023                                      
  --Added New Marketing note Template and Replace Career Job Link                                   
  --Updated by : Srishti Gaur on 09 July 2024                                  
  --Added cId in SiteURl for CABID:10625                                  
--Change History                                   
--SR.No       Name   Date          Changes                                             
--1  Shailesh Desai  22 Aug 2024       Added space in other location address after , CAB ID 10758                                  
--2  Brijesh   10/01/2024    insert data in EmailToCandidateTemplateTxn and update the email body accordingly                                  
--3  Vaibhavi   10/10/2024    CAB 10809 - Duration change                        
--4  Srishti Gaur  08/10/2024    CABID:10893                 
--5  Srishti Gaur  05/11/2024    CABID:10809               
--6  Srishti Gaur   21/03/2025  Added TalentChannelID and ClientId in URL     
--7  Srishti Gaur 10/04/2025   Making ChannelID dynamic    
                
/*                                      
 EXEC [dbo].[Beta_usp_Generate_Requirement_Marketing_Note]                                      
    @CompanyID = 1                                      
   ,@ViewID = 40                                      
   ,@RequirementID  = 51682                                      
   ,@SkillSet  =NULL                                         
*/                                      
--=================================================================                                      
--DECLARE                                      
@CompanyID TINYINT=1             
,@ViewID INT=2661                  
,@RequirementID INT = 130078             
,@SkillSet VARCHAR(50)=NULL                                     
AS                                      
BEGIN                                      
 BEGIN TRY                                      
  SET NOCOUNT ON                                      
                                      
  DECLARE @ClientID INT=0                                      
  DECLARE @IsSkillSetExist BIT=0                                      
  DECLARE @IsJobTitleStartChar BIT=0                                      
  DECLARE @MandatorySkills VARCHAR(max)=NULL                                      
  DECLARE @RelatedSkills VARCHAR(2000)=NULL                                      
  DECLARE @MarketingNote NVARCHAR(MAX)=NULL                                      
                                        
  DECLARE @ClientName VARCHAR(200),                                      
  @JobTitle VARCHAR(200),                                      
  @JobCode VARCHAR(100),                                      
  @JobLocation VARCHAR(100),                                      
  @Duration VARCHAR(20),                                      
  @StartDate VARCHAR(20),                                      
  @JobDescription VARCHAR(MAX),                                      
  @RequirementSkill VARCHAR(50),                                      
  @OtherLocation VARCHAR(500),                                      
  @CityName VARCHAR(100),                                      
  @StateShortCode VARCHAR(20),                                      
  @IsRemoteLocation BIT,                                      
  @PayRate varchar(500),                                       
  @RateType varchar(500),                                      
  @MinPayRate varchar(500),                                        
  @MaxPayRate varchar(500) ,    
  @CurrencySymbol NVARCHAR(2),        
  @CountryID INT     
                                        
  DECLARE @JDData as table(ParsedJobSummary varchar(max),                                      
  ParsedSkills varchar(max))                                      
                                      
  INSERT INTO @JDData(ParsedJobSummary, ParsedSkills)                                   
  EXEC [AIDataLake].dbo.[USP_Get_ReqirementaMetaData_JDwithSkill] @RequirementID = @RequirementID, @SourceID=1;                                      
                                      
  --SELECT * from @JDData                                      
  --Select top 10 * from ErrorHandling Order by 1 desc                   
  DECLARE @ParsedSkillsValue VARCHAR(MAX); SELECT @ParsedSkillsValue = ParsedSkills FROM @JDData;   --CABID:10893                
                                      
  SELECT @ClientID=ClientID                                       
   ,@IsSkillSetExist=CASE WHEN CHARINDEX(@SkillSet, RequirementJobDescription)>0 THEN 1 ELSE 0 END                                        
   ,@IsJobTitleStartChar=CASE WHEN @ViewID=47 AND JTM.JobTitleText LIKE '[aeiou]%' THEN 1 ELSE 0 END                                      
   ,@MandatorySkills = @ParsedSkillsValue  --CABID:10893                
   --dbo.Beta_Requirement_Skill_For_Marketing(RM.RequirementID,@ViewID)                                      
  FROM RequirementMaster RM WITH(NOLOCK)                                      
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)                                      
    ON JTM.JobTitleID=RM.JobTitleID                                      
   WHERE  RM.CompanyID=@CompanyID AND RequirementID=@RequirementID                                      
                                        
  --CHECK CLIENT ID IS VERIZON CLIENT                                      
  IF @SkillSet IS NOT NULL AND @SkillSet<>''                                      
   BEGIN                                    
    IF @ClientID IN(146, 147, 148, 175, 176, 179, 181, 182, 183, 193, 194)                                      
     BEGIN                                      
      IF @IsSkillSetExist =1                                      
    BEGIN                                      
        SELECT @RelatedSkills=dbo.Beta_Requirement_RelatedSkill_For_Marketing(RM.RequirementID,@SkillSet)                                      
        FROM RequirementMaster RM WITH(NOLOCK)                                      
         WHERE  RM.CompanyID=@CompanyID AND RequirementID=@RequirementID                                      
       END                                      
     END                                      
   END                                      
                                         
                                      
   SELECT @MarketingNote=ViewContent                                      
      FROM ViewMaster WITH(NOLOCK) WHERE ViewID=@ViewID AND CompanyID=@CompanyID                                      
                                         
   -- Mandatory Skills                                    
   --SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills#',@MandatorySkills)                                      
   --SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills1#',@MandatorySkills)                                      
            -- Related Skills                                       
   IF(@RelatedSkills IS NOT NULL AND @RelatedSkills<>'')                                      
    BEGIN                                      
     SET @MarketingNote=Replace(@MarketingNote,'#RelatedSkillsTitle#', 'Related Skills');    
     SET @MarketingNote=REPLACE(@MarketingNote,'#RelatedSkills#',isnull(@RelatedSkills,''))                                      
    END                                      
   ELSE                                      
    BEGIN                                      
     SET @MarketingNote=Replace(@MarketingNote,'#RelatedSkillsTitle#', '');                                      
     SET @MarketingNote=REPLACE(@MarketingNote,'#RelatedSkills#','')                                      
    END                                      
                                      
                                               
   --@OtherLocation                                      
   SELECT                                       
      @OtherLocation=STUFF((select ' or ' + REPLACE(AM.BaseAddress,',', ', ') from RequirementOtherLocation rl WITH (NOLOCK)                                       
     LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID                                 
     WHERE rl.CompanyID=@CompanyID                                      
      AND rl.RequirementID = _out.RequirementID                                      
       FOR XML PATH('')), 1, 1, '')                                      
   FROM RequirementOtherLocation _out WITH (NOLOCK)                                       
   WHERE _out.CompanyID=@CompanyID                                       
      AND _out.RequirementID = @RequirementID                                      
   GROUP BY _out.RequirementID                     
                                      
                                        
  SELECT @JobCode=CASE WHEN @ClientID=217 THEN rm.RequirementCode ELSE (CASE WHEN RM.ClientJobCode IS NOT NULL THEN RM.ClientJobCode ELSE rm.RequirementCode END) END                                      
   ,@StartDate=CASE                                       
    WHEN rm.RequirementOpenDate IS NULL                        
     THEN ''                                      
    ELSE convert(VARCHAR(12), rm.RequirementOpenDate, 101)                                      
    END                                      
                                         
   ,@Duration=rm.RequirementDuration                                      
   ,@ClientName=cm.ClientName                                      
   ,@JobTitle=CASE WHEN @ViewID=47 THEN                                    
     CASE WHEN @IsJobTitleStartChar=1 THEN                                       
       'an ' + jtm.JobTitleText                                       
      ELSE                                       
       'a '+ jtm.JobTitleText                                       
      END                                      
     ELSE                                       
      JTM.JobTitleText                                      
     END                                      
   --,@PayRate = CONCAT(rr.MinPayRate,' - ',rr.MaxPayRate) -- added by kruti                                       
   ,@JobDescription=rm.RequirementJobDescription                                      
   ,@RequirementSkill=rs.MandatorySkill1                                      
   ,@JobLocation=CASE WHEN ISNULL(RM.IsRemoteLocation,0)=1 THEN 'Remote' ELSE REPLACE(AM.BaseAddress,',', ', ') END                                      
   ,@CityName=AM.CityName                                      
   ,@StateShortCode=AM.StateShortName                                      
   ,@IsRemoteLocation=ISNULL(RM.IsRemoteLocation,0)                                      
   ,@MinPayRate = ISNULL(rr.MinPayRate,0) -- added by kruti                                       
   ,@MaxPayRate = ISNULL(rr.MaxPayRate,0) -- added by kruti                                       
   ,@RateType = ISNULL(pr.PayRateTypeText,'NA') -- added by kruti     
    ,@CurrencySymbol =ISNULL(cms.CurrencySymbol,'$')      
   ,@CountryID = rm.CountryID      
  FROM RequirementMaster rm WITH (NOLOCK)                                      
   INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID                                      
   INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID                                      
   LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID                                      
   LEFT JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID                                      
   LEFT OUTER JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID                                      
   left join RequirementRate rr WITH (NOLOCK) on rr.RequirementID = rm.RequirementID -- added by kruti                                      
   left join PayRateTypeMaster pr WITH (NOLOCK) on pr.PayRateTypeID = rr.PayRateTypeID -- added by kruti       
   LEFT JOIN CurrencyMaster cms WITH (NOLOCK)  on rm.CountryID = cms.CountryID    
  WHERE RM.CompanyID=@CompanyID                                     
   AND rm.RequirementID = @RequirementID                                      
                                                         
              
  --SET @MarketingNote=REPLACE(@MarketingNote,'#MinPayRate#', var1); -- added by kruti                          
  --SET @MarketingNote=REPLACE(@MarketingNote,'#MaxPayRate#', var1); -- added by kruti                                       
  --SET @MarketingNote=REPLACE(@MarketingNote,'#PayRateType#', ISNULL(@RateType,'')); -- added by kruti                 
               
--------------------------------------------------------------------------------------  --CABID:10809                
              
DECLARE @VarMinPayRate VARCHAR(12) = ISNULL(CAST(@MinPayRate AS VARCHAR), '0');              
DECLARE @varMaxPayRate VARCHAR(12) = ISNULL(CAST(@MaxPayRate AS VARCHAR), '0');              
DECLARE @varRateType VARCHAR(50) = ISNULL(CAST(@RateType AS VARCHAR), '');     
    
               
SET @MarketingNote = REPLACE(@MarketingNote, '#MinPayRate#', @VarMinPayRate);              
SET @MarketingNote = REPLACE(@MarketingNote, '#MaxPayRate#', @varMaxPayRate);              
SET @MarketingNote = REPLACE(@MarketingNote, '#PayRateType#', @varRateType);       
    
 IF CAST(@VarMinPayRate AS DECIMAL(10, 2)) + CAST(@varMaxPayRate AS DECIMAL(10, 2)) = 0              
BEGIN              
  SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@VarMinPayRate+' - '+'#CurrencySymbol#' +@varMaxPayRate+' ('+@varRateType+')','-');     
  SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@VarMinPayRate+' per '+ @VarRateType, '-');        
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@varMaxPayRate+' per '+ @VarRateType, '-');        
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@VarMinPayRate+'&nbsp;per '+ @VarRateType, '-');        
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@varMaxPayRate+'&nbsp;per '+ @VarRateType, '-');    
END                 
ELSE              
BEGIN              
  SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@VarMinPayRate+' - '+'#CurrencySymbol#' +@varMaxPayRate+' ('+@varRateType+')',@CurrencySymbol+ @VarMinPayRate+' - '+ @CurrencySymbol +@varMaxPayRate+' ('+@varRateType+')'+'(compensation based on experience and qualifications)');    
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@VarMinPayRate+' per '+ @VarRateType,@CurrencySymbol+ @VarMinPayRate + ' per ' + @VarRateType);      
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@varMaxPayRate+' per '+ @VarRateType, @CurrencySymbol+ @varMaxPayRate + ' per ' + @VarRateType);        
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@VarMinPayRate+'&nbsp;per '+ @VarRateType,@CurrencySymbol+ @VarMinPayRate + ' per ' + @VarRateType);        
 SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#' +@varMaxPayRate+'&nbsp;per '+ @VarRateType, @CurrencySymbol+ @varMaxPayRate + ' per ' + @VarRateType);        
END               
    
---------------------------------------------------------------------------------------  --CABID:10809    
   --SET @MarketingNote = REPLACE(@MarketingNote, '#CurrencySymbol#', @CurrencySymbol);      
  SET @MarketingNote=Replace(@MarketingNote,'#RequirementID#', ltrim(rtrim(str(@RequirementID))));                                      
  SET @MarketingNote=REPLACE(@MarketingNote,'#ClientName#', ISNULL(@ClientName,''));         
                                        
  SET @MarketingNote=REPLACE(@MarketingNote,'#JobTitle#', ISNULL(@JobTitle,''));                                      
                                      
  IF(@CityName IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#CityName#', ISNULL(@CityName,''));                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#CityName#', '');                                      
                                      
  IF(@StateShortCode IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#StateShortCode#', ISNULL(@StateShortCode,''));                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#StateShortCode#', '');                                      
                                      
                                        
  IF(@JobCode IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#JobCode#', ISNULL(@JobCode,''));                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#JobCode#', '');                                      
                                        
                                      
  IF(@JobLocation IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#JobLocation#',CASE WHEN @IsRemoteLocation=1 THEN 'Remote' ELSE  @JobLocation END);                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#JobLocation#', '');                                      
  Declare @DurationMsgView BIT = 0 ,@NumericDuration INT;    
                                      
   SET @NumericDuration = LEFT(@Duration, PATINDEX('%[^0-9]%', @Duration + ' ') - 1);    
IF EXISTS (    
    SELECT 1    
    FROM AppConfig WITH (NOLOCK)    
    WHERE KeyText = 'RCI.DurationInMarketing'    
      AND CHARINDEX(',' + CAST(@ViewID AS VARCHAR) + ',', ',' + KeyValue + ',') > 0    
)    
BEGIN    
SET @DurationMsgView = 1    
END    
ELSE    
BEGIN    
SET @DurationMsgView = 0    
END    
                                                                   
IF (@Duration IS NOT NULL AND @Duration <> '')
BEGIN
    IF (@NumericDuration > 0)
    BEGIN
        SET @MarketingNote = REPLACE(
            @MarketingNote,
            '#Duration#',
            CASE 
                WHEN @DurationMsgView = 1 
                    THEN @Duration + ', extension possible based on needs and performance'
                ELSE @Duration
            END
        );
    END
    ELSE
    BEGIN
        SET @MarketingNote = REPLACE(@MarketingNote, '#Duration#', '-');
    END
END
ELSE
BEGIN
    SET @MarketingNote = REPLACE(@MarketingNote, '#Duration#', '-');
END
                                    
                                   
  IF(@StartDate IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#StartDate#', @StartDate);                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#StartDate#', '');                                      
                                      
          
                                      
  IF(@JobDescription IS NOT NULL)             
   SET @MarketingNote=REPLACE(@MarketingNote,'#JobDescription#', @JobDescription);                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#JobDescription#', '');                                      
  --Skills                                      
  IF(@MandatorySkills IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills#', @MandatorySkills);                                      
  ELSE                             SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills#', '');                                      
                                        
  IF(@MandatorySkills IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills1#', @MandatorySkills);                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#MandatorySkills1#', '');                                      
                                        
  IF(@RequirementSkill IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#RequirementSkill#', @RequirementSkill);                                      
ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#RequirementSkill#', '');                                      
                                        
  IF(@OtherLocation IS NOT NULL)                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#OtherLocation#', ISNULL(@OtherLocation,''));                                      
  ELSE                                      
   SET @MarketingNote=REPLACE(@MarketingNote,'#OtherLocation#', '');                                      
                                      
  -------------------------------------------------------------------------------------------------                                      
  ----------- Job Summary and Skills to marketing template ----------------------------------------                                      
  -------------------------------------------------------------------------------------------------                                      
   --------@JDData(ParsedJobSummary, ParsedSkills)  SELECT * from ViewMaster  WHERE ViewID IN(2656,2655,2654,2653)                                      
                                      
  IF EXISTS(Select 1 from @JDData)                                      
  BEGIN                              
   ;WITH SplitCTE AS (                              
                                  
   Select RequirementJobDescription,                              
   CHARINDEX('.', RequirementJobDescription) AS FirstBullet,               
   CHARINDEX('.', SUBSTRING(RequirementJobDescription, CHARINDEX('.', RequirementJobDescription) + 1, LEN(RequirementJobDescription))                              
      ) AS SecondBullet                               
   from RequirementMaster with(NOLOCK)  Where RequirementID =  @RequirementID                              
  )                              
  SELECT                               
     -- LEFT(RequirementJobDescription, FirstBullet - 1) AS BeforeFirstBullet,                               
    @JobDescription = CASE WHEN LTRIM(SUBSTRING(RequirementJobDescription, 0, SecondBullet + FirstBullet  + 1  )) = '' Then RequirementJobDescription                               
    ELSE SUBSTRING(RequirementJobDescription, 0, SecondBullet + FirstBullet  + 1  )                              
     END                                
   --SUBSTRING(RequirementJobDescription, SecondBullet + 1, LEN(RequirementJobDescription)) AS AfterSecondBullet                              
  FROM SplitCTE;                              
                              
                              
   DECLARE @PJobsummary VARCHAR(MAX) = ''                                      
   SELECT  @PJobsummary =  ISNULL(ParsedJobSummary,'')                                      
       FROM @JDData;                                      
    IF @PJobsummary = ''                                      
    BEGIN                                      
  SET @PJobsummary = @JobDescription                                      
    END                                      
    SELECT  @MarketingNote =                                       
    REPLACE(                                      
   REPLACE(@MarketingNote,'#ParsedJobSummary#', ISNULL(@PJobsummary,''))                     
   ,'#ParsedSkills#', ISNULL(ParsedSkills,''))                                      
     FROM @JDData;                                      
   -- SELECT @MarketingNote as MarketingNote                                      
   END                                      
  ELSE                                      
  BEGIN                                      
   SELECT  @MarketingNote =                                       
        REPLACE(@MarketingNote,'#ParsedJobSummary#', ISNULL(@JobDescription,''))                                      
                                              
  END                                      
  ------------------------------------------CAB 10836--------------------------------------------------------                                      
                                      
  DECLARE @RangamCareerSiteUrl VARCHAR(500), @SiteUrl VARCHAR(500) = NULL , @RangamCareerSiteUrlnew VARCHAR(500),          
   @ReqCompanyID INT  , @TalentChannelID varchar(1)                         
 DECLARE @TrackLinkClickURL VARCHAR(500);                                
 DECLARE @UrlDetail1 VARCHAR(500);  -- For URL details                        
 DECLARE @UrlDetail2 VARCHAR(500);  -- For URL details                        
                               
 -- Example of URL details (encoded for URL usage)                              
 SET @UrlDetail1 = dbo.UrlEncode('linkName=Marketing Note: Job details&RequirementID='+LTRIM(STR(@RequirementID))+'&ETCTemplateTxnID=#ETCTemplateTxnID#&CandidateID=') +'#CandidateID#';                              
 SET @UrlDetail2 = dbo.UrlEncode('linkName=Marketing Note: Call schedule&RequirementID='+LTRIM(STR(@RequirementID))+'&ETCTemplateTxnID=#ETCTemplateTxnID#&CandidateID=') +'#CandidateID#';                              
      
 SET @ReqCompanyID = (SELECT top 1 CompanyID FROM RequirementMaster WITH (NOLOCK) WHERE RequirementID = @RequirementID);    
     
 IF(@ReqCompanyID = 1)    
 BEGIN    
   SET @TalentChannelID = (SELECT top 1 KeyValue FROM AppConfig WITH (NOLOCK) WHERE KeyText = 'TalentChannelID.SourcePros');                              
 END    
 ELSE    
 BEGIN    
   SET @TalentChannelID = (SELECT top 1 KeyValue FROM AppConfig WITH (NOLOCK) WHERE KeyText = 'TalentChannelID.SourceAbled');                              
 END    
                              
 -- Fetching the career site URL                              
 SELECT @RangamCareerSiteUrl = KeyValue                                      
 FROM AppConfig WITH (NOLOCK)                                      
 WHERE KeyText = 'SiteURL.CRA.Rangam';              
             
  SELECT @RangamCareerSiteUrlnew = KeyValue                                      
 FROM AppConfig WITH (NOLOCK)                                      
 WHERE KeyText = 'TalentArbor.SiteUrl';             
                               
 -- Fetch the track link click URL if enabled                              
IF EXISTS (SELECT * FROM APPCONFIG WITH(NOLOCK) WHERE KeyText = 'Career.TrackLinkClick' AND KeyValue = 1)                                
 BEGIN                                
     SET @TrackLinkClickURL = @RangamCareerSiteUrl + 'Home/TrackLinkClick?';                                
 END                                
                               
 -- Assuming @UrlDetail is a concatenated string like 'linkName=Job%20Detail&RequirementID=53068&CandidateID=9998'                              
 IF ISNULL(@TrackLinkClickURL, '') <> ''                                
 BEGIN                          
SET @SiteUrl = @TrackLinkClickURL + 'urlDetail=' + @UrlDetail1 +               
  '&redirectUrl=' + dbo.UrlEncode(@RangamCareerSiteUrlnew+'job/details/' + LTRIM(STR(@RequirementID)) + '/' + @TalentChannelID + '/' + Cast(@ClientID as varchar(10))) + '/cID=#CandidateID#';                   
END                                
 ELSE                                
 BEGIN                             
     SET @SiteUrl = @RangamCareerSiteUrlnew + 'job/details/' + LTRIM(STR(@RequirementID)) +'/'+@TalentChannelID+'/'+ Cast(@ClientID as varchar(10)) + '/cID=#CandidateID#';                                  
 END                
                         
IF ISNULL(@TrackLinkClickURL, '') <> ''                                
 BEGIN                               
  SET @MarketingNote = REPLACE(@MarketingNote, '#ScheduleUrl#', @TrackLinkClickURL + 'urlDetail=' + @UrlDetail2 + '&redirectUrl=#ScheduleUrl#');                      
 END                     
                    
                    
 -- Replace placeholder in the marketing note                              
 SET @MarketingNote = REPLACE(@MarketingNote, '#JobDescriptionLink#', ISNULL(@SiteUrl, ''));                              
 -- Return the final marketing note                              
 SELECT @MarketingNote AS Notes;                                   
            
            
 END TRY                                                               
 BEGIN CATCH                                      
  EXEC uspErrorHandling                                      
 END CATCH;                            
END

GO

