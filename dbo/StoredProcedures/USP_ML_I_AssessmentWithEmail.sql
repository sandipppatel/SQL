
CREATE PROCEDURE [dbo].[USP_ML_I_AssessmentWithEmail]  
-- =============================================  
-- Author: Sandip Patel  
-- Create date: 04/Apr/2020  
-- Description: to Assess & Email to those candidate score is higher then 60 of ResumeMatch Table.  
-- EXEC [usp_ML_I_AssessmentWithEmail] 76361  
-- =============================================  
/* Update History  
Sr.  UpdatedOn  UpdatedBy  Desc  
1  26/May/2021  Sandip Patel. Remove RequirementMarketing Not If Condition remove.  
2  10/Jun/2021  Sandip Patel Email send when Requirenent  Assing to USer.  
3  23/Sep/2022  Sandip Patel Add Code -- ignore the email to hareshbhai's Email Account.  
4  11/Jun/2025	Sandip Patel  Remove condition, those candidate count 'less than 50 Count'  whose Score is greather 50 
5  05/Aug/2025	Sunil Jadhav  made companyID as requirementId in Beta_Usp_IU_Assessment_With_Email_Artie SP  
DECLARE   
*/  
@RequirementID INT = ''  
AS  
     BEGIN  
         BEGIN TRY  
           SET NOCOUNT ON;  
     DECLARE @UserID   INT    = 1560;  
       
             -- Exclude Testing Requirement Candidate  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM JobTitleMaster JTM WITH (NOLOCK)  
                      INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.JobtitleID = JTM.JobtitleID  
                 WHERE JTM.JobtitleID = 16309  
                       AND RM1.RequirementID = @RequirementID  
             )  
                 BEGIN  
                     RETURN;  
                 END;  
  
   ---- IF User not assign to given Requirement, Skill email for this.  
   IF NOT EXISTS (  
                         SELECT 1  
                         FROM RequirementAssignTxn RAS WITH (NOLOCK)  
                              INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.UserID  
                         WHERE UM.IsActive = 1  
                               AND RAS.IsRequirementAssignedActive = 1  
                               AND RAS.RequirementID = @RequirementID  
                                  
                     )  
                         BEGIN  
                             RETURN  ;  
                         END;  
                       
  
  
             IF (  
                    (  
                        SELECT CASE  
                                   WHEN IsTLApproved = 1  
                                        OR IsRCApproved = 1  
                                   THEN 1  
                                   ELSE 0  
                               END  
                        FROM RequirementUserTxn RM WITH (NOLOCK)  
                        WHERE RM.RequirementID = @RequirementID  
                    ) = 1)  
                 BEGIN  
                     DECLARE @ClientCoolingOffPeriod INT= 0;  
                     DECLARE @EndDate DATETIME= NULL;  
                     DECLARE @ClientID INT= 0;  
					 DECLARE @CompanyID INT=NULL;
					 
					 SELECT
						 @Clientid = RM.ClientID,
						 @CompanyID=RM.CompanyID
					 FROM RequirementMaster rm WITH (NOLOCK)
					 WHERE rm.RequirementID = @RequirementID

                     CREATE TABLE #tblReturn  
                     (rowId       INT IDENTITY(1, 1),  
                      CandidateID INT,  
                      EndDate     DATETIME NULL,  
                      IsInCooling BIT NULL,  
						UserID     INT NULL  
                     );  
  
  
      CREATE TABLE #tblRMCand  
                     (rowId       INT IDENTITY(1, 1),  
                      CandidateID INT,  
      UserID     INT NULL,  
      Score DECIMAL (5,2) NULL  
                     );  
  
                     --GET REQUIREMENT'S CLIENT AND ITS COOLING PERIOD.  
                     SELECT @ClientCoolingOffPeriod = cm.CoolingOffPeriod,  
                            @Clientid = cm.ClientID  
                     FROM RequirementMaster rm WITH (NOLOCK)  
                          INNER JOIN ClientMaster cm WITH (NOLOCK) ON rm.ClientID = cm.ClientID  
                     WHERE rm.RequirementID = @RequirementID  
                           AND cm.CoolingOffPeriod IS NOT NULL;  
  
    --=====================CHECK HIRED ON COOLING PERIOD==========================================  
  
    ---- Score 50+   
                      
    --IF (SELECT COUNT(1) FROM ResumeMatch TC WITH (NOLOCK)  
    --                                WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
    --                                      AND Score > 50 and UserID = @UserID) <= 50  
    -- BEGIN  
    -- --select 'less than 50 Count'  
    --  INSERT INTO #tblReturn( CandidateID ,EndDate,IsInCooling ,UserID)  
    --                 SELECT top 50 TC.CandidateID,  
    --                                (  
    --                                    SELECT TOP 1 MAX(EE.EmploymentExpectedEndDate)  
    --                                    FROM EmploymentEnd ee WITH (NOLOCK)  
    --                                         INNER JOIN EmploymentOfferAcceptedTXN eot WITH (NOLOCK) ON ee.EmploymentOATXNID = eot.EmploymentOATXNID  
    --                                         INNER JOIN OfferAcceptedTXN otxn WITH (NOLOCK) ON otxn.OfferAcceptedTXNID = eot.OfferAcceptedTXNID  
    --                                         INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.MultipleSelectionID = otxn.MultipleSelectionID  
    --                                         INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID  
    --                                         INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID  
    --                                    WHERE CandidateID = TC.CandidateID  
    --                                          AND rm.ClientID = @ClientID  
    --                                          AND NOT EXISTS  
    --        (  
    --         SELECT 1  
    --         FROM JobTitleMaster JTM WITH (NOLOCK)  
    --         WHERE JTM.JobtitleID = 16309  
    --            AND JTM.JobtitleID = RM.JobtitleID  
    --        )  
    --                                    GROUP BY EE.EmploymentOATXNID,  
    --                                             EE.ModifiedDate  
    --                                    HAVING ee.ModifiedDate =  
    --                                    (  
    --                                        SELECT MAX(ModifiedDate)  
    --                                        FROM EmploymentEnd ee1 WITH (NOLOCK)  
    --                                        WHERE ee1.EmploymentOATXNID = ee.EmploymentOATXNID  
    --                                    )  
    --                                ),  
    --                                       0, UserID  
    --                                FROM ResumeMatch TC WITH (NOLOCK)  
    --                                WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
    --                                      and UserID = @UserID  
    --                                ORDER BY Score DESC;  
  
    --    INSERT INTO #tblRMCand(CandidateID, UserID, Score)  
    --    SELECT TOP 50 TC.CandidateID, UserID, Score  
    --     FROM ResumeMatch TC WITH (NOLOCK)  
    --                                WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
    --                                      AND UserID = @UserID  
    --        AND TC.CandidateID <> 640339  
    --                                ORDER BY Score DESC;  
  
    -- END  
    -- ELSE  
     BEGIN  
  
  
                       INSERT INTO #tblReturn( CandidateID ,EndDate,IsInCooling ,UserID)  
                       SELECT TC.CandidateID,  
                                    (  
                                        SELECT TOP 1 MAX(EE.EmploymentExpectedEndDate)  
                                        FROM EmploymentEnd ee WITH (NOLOCK)  
                                             INNER JOIN EmploymentOfferAcceptedTXN eot WITH (NOLOCK) ON ee.EmploymentOATXNID = eot.EmploymentOATXNID  
                                             INNER JOIN OfferAcceptedTXN otxn WITH (NOLOCK) ON otxn.OfferAcceptedTXNID = eot.OfferAcceptedTXNID  
                                             INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.MultipleSelectionID = otxn.MultipleSelectionID  
                                             INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID  
                                             INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID  
                                        WHERE CandidateID = TC.CandidateID  
                         AND rm.ClientID = @ClientID  
                                              AND NOT EXISTS  
                                        (  
                                            SELECT 1  
                                            FROM JobTitleMaster JTM WITH (NOLOCK)  
                                            WHERE JTM.JobtitleID = 16309  
                                                  AND JTM.JobtitleID = RM.JobtitleID  
                                        )  
                                        GROUP BY EE.EmploymentOATXNID,  
                                                 EE.ModifiedDate  
                                        HAVING ee.ModifiedDate =  
                                        (  
                                            SELECT MAX(ModifiedDate)  
                                            FROM EmploymentEnd ee1 WITH (NOLOCK)  
                                            WHERE ee1.EmploymentOATXNID = ee.EmploymentOATXNID  
                                        )  
                                    ),  
                                           0, UserID  
                                    FROM ResumeMatch TC WITH (NOLOCK)  
                                    WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
                                          --AND Score > 50
										  AND UserID = @UserID;  
  
		INSERT INTO #tblRMCand(CandidateID, UserID)  
        SELECT  TC.CandidateID, UserID  
         FROM ResumeMatch TC WITH (NOLOCK)  
                                    WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
                                          --AND Score > 50 
										  AND UserID = @UserID  
            AND CandidateID <> 640339  
                                    ORDER BY Score DESC;  
     END  
	  
   
  
                     UPDATE #tblReturn  
                       SET  
                           EndDate = DATEADD(MONTH, ISNULL(@ClientCoolingOffPeriod, 0), EndDate),  
                           IsInCooling = CASE  
                                             WHEN DATEADD(MONTH, ISNULL(@ClientCoolingOffPeriod, 0), EndDate) <= GETDATE()  
                                             THEN 1  
                                             ELSE 0  
                                         END;  
                     DELETE FROM #tblReturn  
                     WHERE IsInCooling = 1;  
    
    
    
           
  
                     --- Start for assessment  
                     DECLARE @RequirementMarketingNoteText VARCHAR(MAX)= '', @SubjectLine VARCHAR(MAX)= '',   
                     @MarketingBody VARCHAR(MAX)= '', @MarketingSubjectLine VARCHAR(MAX)= '',@FromEmailID INT= 0, @TemplateId int  = 137;  
					
					 
					--IF DATENAME(WEEKDAY, getdate()) in  ('Monday', 'Wednesday','Friday')
					--BEGIN
					--	SET @TemplateId = 113;
					--END
					--ELSE IF DATENAME(WEEKDAY, getdate()) in  ('Tuesday', 'Thursday','Saturday') 
					--BEGIN
					--	SET @TemplateId = 128;
					--END
	

                     DECLARE @UName VARCHAR(50), @FromEmail VARCHAR(255), @UExt VARCHAR(5), @UWorkPhone VARCHAR(15);  
       
                     SELECT @MarketingBody = TemplateFile, @SubjectLine = TemplateTitle
						 FROM TemplateMaster TM WITH (NOLOCK)  
						 WHERE TM.TemplateID = @TemplateId  
  
                    SELECT @RequirementMarketingNoteText = RequirementMarketingNoteText  
						 FROM RequirementMarketingNote RM WITH (NOLOCK)  
						 WHERE RM.RequirementID = @RequirementID;  
  
                     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM RequirementAssignTxn RAS WITH (NOLOCK)  
                              INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.UserID  
                         WHERE UM.IsActive = 1  
                               AND RAS.IsRequirementAssignedActive = 1  
                               AND RAS.RequirementID = @RequirementID  
                               AND IsPrimary = 1  
                     )  
                         BEGIN  
                             SELECT @UserID = MAX(RAS.UserID)  
                             FROM RequirementAssignTxn RAS WITH (NOLOCK)  
                                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.UserID  
                             WHERE UM.IsActive = 1  
                 AND RAS.IsRequirementAssignedActive = 1  
                                   AND RAS.RequirementID = @RequirementID  
                                   AND IsPrimary = 1;  
                         END;  
                     ELSE  
                     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM RequirementAssignTxn RAS WITH (NOLOCK)  
                              INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.UserID  
                         WHERE UM.IsActive = 1  
                               AND RAS.IsRequirementAssignedActive = 1  
                               AND RAS.RequirementID = @RequirementID  
                     )  
                         BEGIN  
                             SELECT @UserID = MAX(RAS.UserID)  
                             FROM RequirementAssignTxn RAS WITH (NOLOCK)  
                                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.UserID  
                             WHERE UM.IsActive = 1  
                                   AND RAS.IsRequirementAssignedActive = 1  
                                   AND RAS.RequirementID = @RequirementID;  
                         END;  
  
                     SELECT @UName = DisplayUserName,  
                            @UExt = Extension,  
                            @UWorkPhone = WorkPhone  
                     FROM UserMaster UM WITH (NOLOCK)  
                     WHERE um.UserID = @UserID;  
  
  
                     SELECT @FromEmail = Email,  
                            @FromEmailID = FromEmailID  
                     FROM FromEmailMaster WITH (NOLOCK)  
                     WHERE UserID = @UserID;  
  
  

     --                SET @RequirementMarketingNoteText = REPLACE(REPLACE(REPLACE(REPLACE(@RequirementMarketingNoteText, '#UserName#', isnull(@UName, '')), '#UserEmail#', isnull(@FromEmail, '')), '#UserDirectPhone#',  
     --                                                                                                                                                                                              CASE  
     --                                                                                                                                                                                                  WHEN @UWorkPhone IS NOT NULL  
     --                                                                                                                                                                                                       AND @UWorkPhone != '908-704-8843'  
     --                                                                                                                                                                                                  THEN '<b>Direct Phone : </b>'+ ISNULL(@UWorkPhone,'')  
     --                                                                                                                                                                                                    ELSE ''  
     --                                                                                                                                                                                              END), '#ExtNo#', isnull(@UExt, ''));  
					--SELECT 
					--	@SubjectLine = CASE WHEN @TemplateId = 128
					--		  THEN
					--				   REPLACE(REPLACE(@SubjectLine, '#JobTitle#',ISNULL(JTM.JobTitleText ,'')),'#RequirementLocation#',ISNULL(AD.MainAddress,'')  )   ---ISNULL(JTM.JobTitleText ,'')+' in '+ ISNULL(AD.CityName,'') +', '+ ISNULL(AD.StateShortName,'') + ' from Rangam.'
					--		  WHEN  @TemplateId = 113
					--			THEN
					--				   ISNULL(JTM.JobTitleText ,'')+' in '+ ISNULL(AD.CityName,'') +', '+ ISNULL(AD.StateShortName,'') + ' from Rangam.'  
					--			END
					--  ,@MarketingBody = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@MarketingBody,'#RecruiterName#',isnull(@UName, '')) ,'#JobTitle#',ISNULL(JTM.JobTitleText,'')),'#ClientName#',''),'#RequirementLocation#',ISNULL(AD.MainAddress,''))
					--		,'#JobDescription#', 'https://careers.rangam.com/jobs/jobdetails/' + CAST(RM.RequirementID AS VARCHAR(20) ) ),'#RecruiterSignature#','<b>'+isnull(@UName, '')+'</b>')  
					--		   --, '#PhoneNo#','<b>908-704-8843</b>')  
					--		   , '#ExtNo#','-<b>'+isnull(@UExt, '')+'</b>')  
					--		   , '#UserDirectPhone#', CASE  
					--												WHEN @UWorkPhone IS NOT NULL  
					--															AND @UWorkPhone != '908-704-8843'  
					--														THEN '<b>Direct Phone : </b>'+ ISNULL(@UWorkPhone,'')  
					--														ELSE ''  
					--													END)
					--			,'#JobType#', ISNULL(JT.JobTypeText,'')
					--													)
					--			, '#RecruiterPhone#', CASE
     --                                               WHEN @UWorkPhone IS NOT NULL
     --                                                   AND @UWorkPhone != '908-704-8843'
     --                                               THEN '<b>'+ ISNULL(@UWorkPhone,'') +'</b>'
     --                                               ELSE ''
     --                                           END)
     --                FROM RequirementMaster rm WITH (NOLOCK)  
     --                     INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID  
     --                     LEFT OUTER JOIN RequirementMarketingNote RMN WITH (NOLOCK) ON RMN.RequirementID = rm.RequirementID  
     --                     INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = rm.JobTitleID  
     --                     LEFT JOIN JobtypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = rm.JobTypeID
     --                     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
     --                     LEFT JOIN Beta_vw_AddressDetail AD ON AD.AddressID = RL.AddressID  
     --                WHERE RM.RequirementID = @RequirementID;  
                       

  DECLARE @IsSkillSetExist BIT=0                          
	  DECLARE @IsJobTitleStartChar BIT=0                          
	  DECLARE @MandatorySkills VARCHAR(max)=NULL                          
	  DECLARE @RelatedSkills VARCHAR(2000)=NULL                          




  
                            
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
	  @viewID INT =0                         

	  DECLARE @JDData as table(ParsedJobSummary varchar(max),                          
	  ParsedSkills varchar(max))                          
                          
	  INSERT INTO @JDData(ParsedJobSummary, ParsedSkills)                          
	  EXEC [AIDataLake].dbo.[USP_Get_ReqirementaMetaData_JDwithSkill] @RequirementID = @RequirementID, @SourceID=1;                          
    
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
	
	  SELECT @JobCode = rm.RequirementCode -----CASE WHEN @ClientID=217 THEN rm.RequirementCode ELSE (CASE WHEN RM.ClientJobCode IS NOT NULL THEN RM.ClientJobCode ELSE rm.RequirementCode END) END                          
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
	  FROM RequirementMaster rm WITH (NOLOCK)                          
	   INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID                          
	   INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID                          
	   LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID                          
	   LEFT JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID                          
	   LEFT OUTER JOIN RequirementSkill rs WITH (NOLOCK) ON rs.RequirementID = rm.RequirementID                          
	   left join RequirementRate rr WITH (NOLOCK) on rr.RequirementID = rm.RequirementID -- added by kruti                          
	   left join PayRateTypeMaster pr WITH (NOLOCK) on pr.PayRateTypeID = rr.PayRateTypeID -- added by kruti                          
	  WHERE                        
		rm.RequirementID = @RequirementID  
   
DECLARE @VarMinPayRate VARCHAR(12) = ISNULL(CAST(@MinPayRate AS VARCHAR), '0'); DECLARE @varMaxPayRate VARCHAR(12) = ISNULL(CAST(@MaxPayRate AS VARCHAR), '0'); DECLARE @varRateType VARCHAR(50) = ISNULL(CAST(@RateType AS VARCHAR), '');   SET @MarketingBody
 = REPLACE(@MarketingBody, '#MinPayRate#', @VarMinPayRate); 
 SET @MarketingBody = REPLACE(@MarketingBody, '#MaxPayRate#', @varMaxPayRate); 
 SET @MarketingBody = REPLACE(@MarketingBody, '#PayRateType#', @varRateType);    
 IF CAST(@VarMinPayRate AS DECIMAL(10, 2)) + CAST(@varMaxPayRate AS DECIMAL(10, 2)) = 0 
 BEGIN     
 SET @MarketingBody = REPLACE(@MarketingBody, '$'+@VarMinPayRate+' - $'+@varMaxPayRate+' ('+@varRateType+')', '-'); END 
 ELSE 
 BEGIN     
 SET @MarketingBody = REPLACE(@MarketingBody, '$'+@VarMinPayRate+' - $'+@varMaxPayRate+'('+@varRateType+')','$'+@VarMinPayRate+' - $'+@varMaxPayRate+' ('+@varRateType+')'+'(compensation based on experience and qualifications)'); END  
  
SET @MarketingBody=Replace(@MarketingBody,'#RequirementID#', ltrim(rtrim(str(@RequirementID))));                          
  SET @MarketingBody=REPLACE(@MarketingBody,'#ClientName#', ISNULL(@ClientName,''));                          
                            
  SET @MarketingBody=REPLACE(@MarketingBody,'#JobTitle#', ISNULL(@JobTitle,''));                          
                          
  IF(@CityName IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#CityName#', ISNULL(@CityName,''));                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#CityName#', '');                          
                          
  IF(@StateShortCode IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#StateShortCode#', ISNULL(@StateShortCode,''));                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#StateShortCode#', '');                          
                          
                            
  IF(@JobCode IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#JobCode#', ISNULL(@JobCode,''));                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#JobCode#', '');                          
                            
                          
  IF(@JobLocation IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#JobLocation#',CASE WHEN @IsRemoteLocation=1 THEN 'Remote' ELSE  @JobLocation END);                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#JobLocation#', '');                          
                            
                           
                          
  IF(@Duration IS NOT NULL AND @Duration <> '')                          
   IF ISNUMERIC(@Duration) > 0                          
    BEGIN                          
 --, extension possible based on needs and performance                  
     SET @MarketingBody=REPLACE(@MarketingBody,'#Duration#', @Duration + ' Months, extension possible based on needs and performance');                          
    END                          
   ELSE                            
    BEGIN                          
     SET @MarketingBody=REPLACE(@MarketingBody,'#Duration#', @Duration + ', extension possible based on needs and performance');                          
    END                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#Duration#', '-');                          
                          
  IF(@StartDate IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#StartDate#', @StartDate);                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#StartDate#', '');                          
                       
  ----Skills                          
  IF(@MandatorySkills IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#MandatorySkills#', @MandatorySkills);                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#MandatorySkills#', '');                          
                            
  IF(@MandatorySkills IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#MandatorySkills1#', @MandatorySkills);                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#MandatorySkills1#', '');                          
                            
  IF(@RequirementSkill IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#RequirementSkill#', @RequirementSkill);                          
ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#RequirementSkill#', '');                          
                            
  IF(@OtherLocation IS NOT NULL)                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#OtherLocation#', ISNULL(@OtherLocation,''));                          
  ELSE                          
   SET @MarketingBody=REPLACE(@MarketingBody,'#OtherLocation#', '');                          
 

 --SET @MarketingBody = (
 --                       SELECT REPLACE(@MarketingBody, '#RequirementLocation#', ISNULL(AD.MainAddress, ''))
 --                       FROM RequirementLocation RL WITH (NOLOCK)
 --                       LEFT JOIN Beta_vw_AddressDetail AD ON AD.AddressID = RL.AddressID
 --                       WHERE RL.RequirementID = @RequirementID
 --                     )
	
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
                  
                  
   DECLARE @PJobsummary VARCHAR(200) = ''                          
   SELECT  @PJobsummary =  ISNULL(ParsedJobSummary,'')                          
       FROM @JDData;                          
    IF @PJobsummary = ''                          
    BEGIN                          
  SET @PJobsummary = @JobDescription                          
    END
	  SET  @MarketingBody =  ( SELECT                        
    REPLACE(                          
   REPLACE(@MarketingBody,'#ParsedJobSummary#', ISNULL(@PJobsummary,''))                          
   ,'#ParsedSkills#', ISNULL(ParsedSkills,''))                          
     FROM @JDData)                          
   -- SELECT @MarketingBody as MarketingNote                          
   END 
   ELSE                          
  BEGIN  
  
SET @MarketingBody = (
    SELECT REPLACE(@MarketingBody, '#ParsedJobSummary#', ISNULL(@JobDescription, ''))
         )
  END  


                          
  DECLARE @RangamCareerSiteUrl VARCHAR(500), 
  @SiteUrl VARCHAR(500) = NULL;                
 DECLARE @TrackLinkClickURL VARCHAR(500);                  
 DECLARE @UrlDetail1 VARCHAR(500);  -- For URL details          
 DECLARE @UrlDetail2 VARCHAR(500);  -- For URL details          
                 
 -- Example of URL details (encoded for URL usage)                
 SET @UrlDetail1 = dbo.UrlEncode('linkName=Marketing Note: Job details&RequirementID='+CAST(LTRIM(STR(@RequirementID))AS VARCHAR(25))+'&ETCTemplateTxnID=#ETCTemplateTxnID#&CandidateID=') +'#CandidateID#';                
 SET @UrlDetail2 = dbo.UrlEncode('linkName=Marketing Note: Call schedule&RequirementID='+CAST(LTRIM(STR(@RequirementID))AS VARCHAR(25)) +'&ETCTemplateTxnID=#ETCTemplateTxnID#&CandidateID=') +'#CandidateID#';                
       
                
  --Fetching the career site URL                
 SET @RangamCareerSiteUrl =(SELECT TOP 1 KeyValue from Appconfig WITH(NOLOCK) Where KeyText = 'Talentarbor.SiteUrl' ORDER BY 1 DESC)
 

 DECLARE @ChannleID INT = (SELECT TalentChannelID 
                                       FROM LinkedServerMaster WITH(NOLOCK) 
                                       WHERE CompanyID =@CompanyID)



  
 -- Fetch the track link click URL if enabled                
IF EXISTS (SELECT 1 FROM APPCONFIG WITH(NOLOCK) WHERE KeyText = 'Career.TrackLinkClick' AND KeyValue = 0)                  
 BEGIN                  
     SET @TrackLinkClickURL = @RangamCareerSiteUrl + 'Home/TrackLinkClick?';                  
 END                  
                
 IF ISNULL(@TrackLinkClickURL, '') <> ''                  
 BEGIN            
     SET @SiteUrl = @TrackLinkClickURL +'urlDetail=' + @UrlDetail1 + '&redirectUrl=' + dbo.UrlEncode('JobSeeker/JobDetails?' +'rid='+CAST ((LTRIM(STR(@RequirementID)))AS VARCHAR(25))) + '&tid='+CAST (@ChannleID AS VARCHAR(25))+'&cid='+CAST (@ClientID AS VARCHAR(25));                
 END                  
 ELSE                  
 BEGIN               
       SET @SiteUrl = @RangamCareerSiteUrl + 'JobSeeker/JobDetails?rid=' + CAST ((LTRIM(STR(@RequirementID)))AS VARCHAR(25)) +'&tid='+CAST (@ChannleID AS VARCHAR(25))+'&cid='+CAST (@ClientID AS VARCHAR(25));    
END                  


IF ISNULL(@TrackLinkClickURL, '') <> ''                  
 BEGIN                 
  SET @MarketingBody = REPLACE(@MarketingBody, '#ScheduleUrl#', @TrackLinkClickURL + 'urlDetail=' + @UrlDetail2 + '&redirectUrl=#ScheduleUrl#');        
 END  
 
   -- Replace placeholder in the marketing note                
 SET @MarketingBody = REPLACE(@MarketingBody, '#JobDescriptionLink#', ISNULL(@SiteUrl, ''));                
 -- Return the final marketing note   


                     SET @RequirementMarketingNoteText = REPLACE(REPLACE(REPLACE(REPLACE(@RequirementMarketingNoteText, '#UserName#', isnull(@UName, '')), '#UserEmail#', isnull(@FromEmail, '')), '#UserDirectPhone#',  
                               CASE  
                                   WHEN @UWorkPhone IS NOT NULL  
                                        AND @UWorkPhone != '908-704-8843'  
                                   THEN '<b>Direct Phone : </b>'+ ISNULL(@UWorkPhone,'')  
                                     ELSE ''  
                               END), '#ExtNo#', isnull(@UExt, ''));   
 

					SELECT 
						@SubjectLine = CASE WHEN @TemplateId = 137
							  THEN 
									   REPLACE(REPLACE(@SubjectLine, '#JobCode#',@JobCode),'#JobTitle#',@JobTitle  )   
							  
								END
             , @MarketingBody = REPLACE(
                           REPLACE(
                               REPLACE(
                                   REPLACE(
                                       REPLACE(
                                           REPLACE(
                                               REPLACE(
                                                   REPLACE(
                                                       REPLACE(
                                                           REPLACE(
                                                               @MarketingBody,
                                                               '#RecruiterName#', ISNULL(@UName, '')
                                                           ),
                                                           '#JobTitle#', ISNULL(JTM.JobTitleText, '')
                                                       ),
                                                       '#ClientName#', ''
                                                   ),
                                                   '#RequirementLocation#', ISNULL(AD.BaseAddress, '')
                                               ),
                                               '#ParsedJobSummary#', @SiteUrl 
                                           ),
                                           '#RecruiterSignature#', '<b>' + ISNULL(@UName, '') + '</b>'
                                       ),
                                       '#ExtNo#', '-<b>' + ISNULL(@UExt, '') + '</b>'
                                   ),
                                   '#UserDirectPhone#', 
                                   CASE
                                       WHEN @UWorkPhone IS NOT NULL AND @UWorkPhone != '908-704-8843'
                                           THEN '<b>Direct Phone : </b>' + ISNULL(@UWorkPhone, '')
                                       ELSE ''
                                   END
                               ),
                               '#JobType#', ISNULL(JT.JobTypeText, '')
                           ),
                           '#RecruiterPhone#',
                           CASE
                               WHEN @UWorkPhone IS NOT NULL AND @UWorkPhone != '908-704-8843'
                                   THEN '<b>' + ISNULL(@UWorkPhone, '') + '</b>'
                               ELSE ''
                           END
                       )

                     FROM RequirementMaster rm WITH (NOLOCK)  
                          INNER JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID  
                          LEFT OUTER JOIN RequirementMarketingNote RMN WITH (NOLOCK) ON RMN.RequirementID = rm.RequirementID  
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = rm.JobTitleID  
                          LEFT JOIN JobtypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = rm.JobTypeID
                          LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
                          LEFT JOIN Beta_vw_AddressDetail AD ON AD.AddressID = RL.AddressID  
                     WHERE RM.RequirementID = @RequirementID;  






      DECLARE @CIDs VARCHAR(MAX)= '', @EmailTo VARCHAR(MAX)= '';  
  
                     SELECT @CIDs = STUFF(  
                                         (  
                                             SELECT DISTINCT  
                                                    ';'+LTRIM(RTRIM(STR(CandidateID)))  
                                             FROM #tblRMCand ResumeMatch WITH (NOLOCK)  
                                             WHERE NOT EXISTS  
                                             (  
                                                 SELECT 1  
                                                 FROM Selection S WITH (NOLOCK)  
                                                 WHERE S.RequirementID = @RequirementID  
                                                       AND s.CandidateID = ResumeMatch.CandidateID  
                                                       AND s.RequirementID = @RequirementID  
                                             )  
          AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = ResumeMatch.CandidateID)  
          AND NOT EXISTS(SELECT 1 FROM CandidateFlag cf  WITH(NOLOCK) Where cf.CandidateID = ResumeMatch.CandidateID and FlagID IN (2,4,8,11,14))  
                                                   --Exclude UNSUBSCRIBE AND BLACKLISTED CANDIDATE AND NOT HIRABLE FOR CLIENT -----------  
                                                   AND NOT EXISTS  
                                             (  
                                                 SELECT 1  
                                                 FROM CandidateNotRehireable CNR WITH (NOLOCK)  
                                                      INNER JOIN CandidateNotRehireableTxn CNRT WITH (NOLOCK) ON CNR.CandidateNotRehireableID = CNRT.CandidateNotRehireableID  
                                                      INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.ClientID = CNRT.ClientID  
                                                 WHERE RM1.RequirementID = @RequirementID  
                                                       AND RM1.RequirementID = @RequirementID  
                                                       AND CNR.CandidateID = ResumeMatch.CandidateID  
                                             )  
                                                 -- INCLUSE THE HIRED CANDIDATES, THOSE ARE NOT ON COOLING PERIOD -----------  
                                                 AND EXISTS  
                                             (  
                                                 SELECT 1  
                                                 FROM #tblReturn T  
                                                 WHERE t.CandidateID = ResumeMatch.CandidateID  
                                             )  
                                             FOR XML PATH('')  
  ), 1, 1, '');  
                     SELECT @EmailTo = STUFF(  
                                            (  
                                                SELECT DISTINCT  
                                                       ';'+LTRIM(RTRIM((Cm.Email)))  
                                                FROM #tblRMCand ResumeMatch WITH (NOLOCK)  
                                                     INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = ResumeMatch.CandidateID  
                                                WHERE NOT EXISTS  
                                                (  
                                                    SELECT 1  
                                                    FROM Selection S WITH (NOLOCK)  
                                                    WHERE S.RequirementID = @RequirementID  
                                                          AND s.CandidateID = ResumeMatch.CandidateID  
                                                          AND s.RequirementID = @RequirementID  
                                                )  
            AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = ResumeMatch.CandidateID)  
            AND NOT EXISTS(SELECT 1 FROM CandidateFlag cf  WITH(NOLOCK) Where cf.CandidateID = ResumeMatch.CandidateID and FlagID IN (2,4,8,11,14))  
                                                      --Exclude UNSUBSCRIBE AND BLACKLISTED CANDIDATE AND NOT HIRABLE FOR CLIENT  
                                                      AND NOT EXISTS  
                                                (  
                                                    SELECT 1  
                                                    FROM CandidateNotRehireable CNR WITH (NOLOCK)  
                                                         INNER JOIN CandidateNotRehireableTxn CNRT WITH (NOLOCK) ON CNR.CandidateNotRehireableID = CNRT.CandidateNotRehireableID  
                                                         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.ClientID = CNRT.ClientID  
                                                    WHERE RM1.RequirementID = @RequirementID  
                                                          AND RM1.RequirementID = @RequirementID  
                                                          AND CNR.CandidateID = ResumeMatch.CandidateID  
                                                )   
                                                    -- INCLUSE THE HIRED CANDIDATES, THOSE ARE NOT ON COOLING PERIOD -----------  
                                                    AND EXISTS  
                                                (  
                                                    SELECT 1  
                                                    FROM #tblReturn T  
                                                    WHERE t.CandidateID = ResumeMatch.CandidateID  
                                                )  
                                                FOR XML PATH('')  
                                            ), 1, 1, '');  
                     IF @CIDs IS NOT NULL  
                        AND @EmailTo IS NOT NULL  
                         BEGIN  
        ------- Assessment Through Marketing Mail   
                             --EXEC Beta_Usp_IU_Assessment_With_Email  
                             --     @FromEmailID = @FromEmailID,  
                             --     @EmailTo = @EmailTo,  
                             --     @EmailSubject = @SubjectLine,  
                             --     @EmailBody = @RequirementMarketingNoteText,  
                             --     @EmailSentTypeID = 1,  
                             --     @CandidateIDs = @CIDs,  
                             --     @RequirementID = @RequirementID,  
                             --     @PriorityID = 0,  
                             --     @UserID = 1560, ----1560,  
                             --     @CompanyID = 1;  
  
     ------- Assessment Through Arte Mail   
     EXEC [Beta_Usp_IU_Assessment_With_Email_Artie]  
         @FromEmailID = @FromEmailID,  
                                  @EmailTo = @EmailTo,  
                                  @EmailSubject = @SubjectLine,  
                                  @EmailBody = @MarketingBody,    
                                  @EmailSentTypeID = 1,  
                                  @CandidateIDs = @CIDs,  
                                  @RequirementID = @RequirementID,  
                                  @PriorityID = 0,  
                                  @UserID = 1560,  
                                  @CompanyID = @CompanyID;  
  
                             --Select @CIDs  
                         END;  
        --ELSE   
        --BEGIN  
        --Select 'No Cand';  
        --END  
                 END;  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
             --SELECT 0  
         END CATCH;  
     END;

GO

