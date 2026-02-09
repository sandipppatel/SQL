CREATE PROCEDURE [Usp_CandidateImportFromSA]  
  
/*  
Author  : Sandip Patel  
Created On : 04/07/2019  
Description : Update the candidate profile.   
Parameters : EXEC [dbo].[Usp_CandidateImportFromSA]  
--Select * from [TalentArbor].dbo.CandidateMigrateTxn  
--Select Top 100 * from CandidateMAster WITH(NOLOCK) ORDER BY 1 desc  
--------------Restructured by  Kunal Adhikari-------------  
Implemented zipcodde logic to store address info.  
----------------------------------------------------------  
*/  
  
AS  
     BEGIN  
         BEGIN TRY  
               
              ---SET NOCOUNT ON added to prevent extra result sets from  
             SET NOCOUNT ON;  
  
             IF OBJECT_ID('tempdb..#TT') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TT;  
                 END;  
   DECLARE @Flagid TINYINT   
   SELECT @Flagid=(SELECT Flagid FROm FlagMaster WHERE FlagName='TalentArbor-Not special needs')  
  
             CREATE TABLE #TT  
     (SNo                   INT IDENTITY(1, 1),  
      SACandidateID         INT,  
      CandidateMigrateTxnID INT  
     );  
  
             INSERT INTO #TT(SACandidateID, CandidateMigrateTxnID)  
                    SELECT CandidateID, CandidateMigrateTxnID  
                    FROM [TalentArbor].dbo.CandidateMigrateTxn WITH (NOLOCK)  
                    WHERE IsMoved = 0;  
  
          --SELECT * FROM #TT;  
  
  
             DECLARE @Min INT= 1, @max INT= 0;  
     DECLARE @CandidateID INT= 0, --1241124,  
                     @SACandidateID INT= 0, --1241124,  
                     @FirstName VARCHAR(50)= NULL, --'FirstNameSP',  
      @MiddleName VARCHAR(50)=NULL, --Added by kunal  
                     @LastName VARCHAR(50)= NULL, --'LastNameSP',  
                     @Email VARCHAR(255)= NULL, --'kapilkumarSP@rangam.com',  
                     @Mobile VARCHAR(15)= NULL, --'12121212',  
                     @Address1 VARCHAR(200)= NULL, --'Test Migreted Candi Address For SA to SP',  
                     @Address2 VARCHAR(200)=NULL,  
      @ZIPCode NVARCHAR(25)= NULL, --'50839',  
                     @ProfileUrl NVARCHAR(500)= NULL, --'test url',  
                     @IsOn BIT= 1,   
     @Birthdate DATETIME= NULL,   
     @CandidateMigrateTxnID INT= 0,  
     @City VARCHAR(300)=NULL,  
     @StateName NVARCHAR(300)=NULL,  
     @CountryID INT=0,  
     @CountryName VARCHAR(100)=NULL;  
       
             SELECT @max = COUNT(1) FROM #TT;  
  
             WHILE @Min <= @max  
                 BEGIN  
  
                     SElECT @CandidateID = 0, --1241124,  
                     @SACandidateID = 0, --1241124,  
                     @FirstName = NULL, --'FirstNameSP',  
      @MiddleName=NULL,  
                     @LastName = NULL, --'LastNameSP',  
                     @Email = NULL, --'kapilkumarSP@rangam.com',  
                     @Mobile = NULL, --'12121212',  
                     @Address1 = NULL, --'Test Migreted Candi Address For SA to SP',  
      @Address2=NULL,  
                     @ZIPCode = NULL, --'50839',  
                     @ProfileUrl = NULL, --'test url',  
                     @IsOn = 1,   
     @Birthdate = NULL,   
     @CandidateMigrateTxnID = 0,  
     @City=NULL,  
     @StateName=NULL,  
     @CountryID=0,  
     @CountryName=NULL;  
  
  
                     SELECT @SACandidateID = SACandidateID,  
                            @CandidateMigrateTxnID = CandidateMigrateTxnID  
                     FROM #TT WHERE SNo = @min;  
  
      
  
                     SELECT @FirstName = FirstName,  
       @MiddleName= middlename,  
                            @LastName = LastName,  
                            @Email = Email,  
                            @Mobile = Mobile,  
                            @Address1 = [Address],  
                            @ZIPCode = ZipCode,  
                            @ProfileUrl = NULL,  
                            @IsOn = 1,  
                            @Birthdate = Birthdate,  
       @City =City,  
       @StateName=StateName,  
       --@CountryID=CountryID,  
       @CountryName=CountryName  
                     FROM [TalentArbor].dbo.vw_CandidateBasicDetail WITH (NOLOCK)  
                     WHERE CandidateID = @SACandidateID;  
  
      SELECT @CountryID=CountryID FROM Countrymaster WITH (NOLOCK)  
      WHERE CountryName=@CountryName  
  
      IF @CountryID =0   
      BEGIN  
       SET @CountryID  = null  
      END   
  
      IF NOT EXISTS(SELECT  1  FROM zipcodemaster WITH (nolock)  
          WHERE RTRIM(LTRIM(zipcode))  = RTRIM(LTRIM(@ZIPCode)))  
      BEGIN  
         DECLARE @Newlat NUMERIC(9, 6) = NULL,  
         @Newlong NUMERIC(9, 6) = NULL  
  
         SELECT @CountryName=CMM.CountryName,@Newlat=zcm.Latitude,  
          @Newlong=zcm.Longitude   
         FROM [TalentArbor].dbo.zipcodemaster zcm WITH (NOLOCK)  
         INNER JOIN [TalentArbor].dbo.citymaster CM WITH(NOLOCK) ON CM.cityid=zcm.cityid  
         INNER JOIN [TalentArbor].dbo.statemaster SM WITH(NOLOCK) ON SM.stateid=CM.stateid  
         INNER JOIN [TalentArbor].dbo.Countrymaster CMM WITH(NOLOCK) ON CMM.countryid=SM.countryid  
         WHERE RTRIM(LTRIM(zipcode)) = RTRIM(LTRIM(@ZIPCode));   
           
         EXEC TalentArbor.[dbo].[Usp_IU_NewZipCode]   
         @ZipCode=@ZIPCode,  
         @CityName=@City,  
         @CountryName=@CountryName,  
         @StateName=@StateName,  
         @Newlat=@Newlat,  
         @Newlong=@Newlong  
  
      END  
  
                     DECLARE @ID INT= 0, @CreatedOrModifiedBy INT= 55, @AddressID INT= 0,  
      @Stateid INT,@Cityid INT,@ZIPCodeID INT= 0;  
  
                     --Select  @Email , @Mobile  
      SELECT TOP 1 @Stateid=st.stateid,  @Cityid=ct.CityID, @ZIPCodeID = zm.zipcodeid FROM Citymaster CT WITH(NOLOCK)  
       INNER JOIN STATEmaster ST WITH(NOLOCK) ON CT.StateID  = ST.StateID  
       INNER JOIN zipcodemaster ZM WITH(NOLOCK) ON ZM.CityID = CT.CityID  
      WHERE RTRIM(LTRIM(CT.CityName)) = RTRIM(LTRIM(@City)) and RTRIM(LTRIM(ST.StateName))  = RTRIM(LTRIM(@StateName))  
       AND RTRIM(LTRIM(ZM.zipcode)) = RTRIM(LTRIM(@ZIPCode))  
  
  
     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM TalentArbor.[dbo].[CandidateMaster] WITH (NOLOCK)  
                         WHERE Email = @Email  
                               OR   
       (LEN(@Mobile) > 1 OR    
       Mobile = @Mobile )  
                     )  
                         BEGIN  
         GOTO SkipInsertCand;  
                         END;  
  
          
          
                     BEGIN TRANSACTION;  
                     IF @Email IS NOT NULL  
                        AND @Email <> ''  
                        AND @CandidateID = 0  
                         BEGIN  
                         --Print 'Inset into Cand'  
         INSERT INTO TalentArbor.[dbo].[CandidateMaster]  
         (FirstName,  
         MiddleName,  
          LastName,  
          Birthdate,  
          Email,  
          ProfileUpdatedOn,  
          Mobile,  
          CreatedBy,  
          CreatedDate,  
          IsRAR,  
          CompanyID,  
          CountryID  
         )  
                             VALUES  
         (RTRIM(LTRIM(@FirstName)),  
         RTRIM(LTRIM(@MiddleName)),  
          RTRIM(LTRIM(@LastName)),  
          @Birthdate,  
          RTRIM(LTRIM(LOWER(@Email))),  
          GETDATE(),  
          REPLACE(@Mobile, '-', ''),  
          @CreatedOrModifiedBy,  
          GETDATE(),  
          0,  
          1,  
          @CountryID  
         );  
  
                             SET @CandidateID = IDENT_CURRENT('CandidateMaster');  
                                
                     /*----Candidate Imported from TalentArbor system with Not special need ----*/  
  
         IF @CandidateID > 0   
         BEGIN  
         IF OBJECT_ID('tempdb..#CandFlag') IS NOT NULL  
         BEGIN  
         DROP TABLE #CandFlag  
         END;  
  
         Select   
       CandidateTypeId Into #CandFlag  
         FROM  [TalentArbor].dbo.CandidateTypeTxn  
         WHERE CandidateID = @SACandidateID;  
  
        
  
         IF Exists(Select 1  from #CandFlag)  
        BEGIN  
           Insert into  CandidateFlag (CandidateId ,FlagID ,Comment, CompanyID, CreatedDate)  
           Select @CandidateID, @Flagid, 'Candidate import from TalentArbor system.',1,getdate()  from #CandFlag Where CandidateTypeId  = 1   
           UNION ALL  
           Select @CandidateID, @Flagid, 'Candidate import from TalentArbor system.',1,GETDATE()  from #CandFlag Where CandidateTypeId = 4  
        END   
        END  
        /*-----End--------*/  
  
                                                            
         IF(@CandidateID > 0  
                                AND @ZIPCodeID > 0)  
                                 BEGIN  
                                     IF(@AddressID = 0  
                                        OR NOT EXISTS  
                                       (  
                                           SELECT 1  
                                           FROM [AddressMaster] WITH (NOLOCK)  
                                           WHERE AddressID = @AddressID  
                                       ))  
                                         BEGIN  
                                             INSERT INTO TalentArbor.[dbo].[AddressMaster]  
                                             ([address1],  
                                              [address2],  
                                              [zipcodeid]  
                                             )  
                                             VALUES  
                                             (RTRIM(LTRIM(@Address1)),  
                                              (RTRIM(LTRIM(@Address2))),  
                                              @ZIPCodeID  
                                             );  
                                             SET @AddressID = IDENT_CURRENT('AddressMaster');  
                                             INSERT INTO TalentArbor.[dbo].[CandidateContactTxn]  
                                             ([AddressID],  
                                              [CandidateID]  
                                             )  
                                             VALUES  
                                             (@AddressID,  
                                              @CandidateID  
                                             );  
                                         END;  
                                 END;  
                             IF @CandidateID > 0  
                                 BEGIN  
         DECLARE @ResumeID INT  = 0;  
                                     IF NOT EXISTS  
                                     (  
                                         SELECT 1  
                                         FROM CandidatePortal WITH (NOLOCK)  
                                         WHERE CandidateID = @CandidateID  
                                     )  
                                         BEGIN  
                                             INSERT INTO TalentArbor.[DBO].[CandidatePortal]  
                                             (PortalName,  
                                              PortalNameID,  
                                              CANDIDATEID,  
                                              CreatedDate,  
                                              CreatedBy,  
                                              ProfileUrl  
                                             )  
                                             VALUES  
                                             ('TalentArbor ATS',  
                                              22,  
                                              @CandidateID,  
                                              GETDATE(),  
                                              @CreatedOrModifiedBy,  
                                              @ProfileUrl  
                                             );  
                                         END;  
                                     IF(NOT EXISTS  
                             (  
                                           SELECT 1  
                                           FROM TalentArbor.[DBO].[CandidateNotificationOnOff] WITH (NOLOCK)  
                                           WHERE CandidateId = @CandidateId  
                                       ))  
                                         BEGIN  
                                             INSERT INTO TalentArbor.[DBO].CandidateNotificationOnOff  
                                             ([IsOn],  
                                              [OnDatetime],  
                                              [CandidateID],  
                                              [CompanyID]  
                                             )  
                                             VALUES  
                                             (@IsOn,  
                                              GETDATE(),  
                                              @CandidateId,  
                                              1  
                                             );  
                                         END;  
  
            
           --Add CandidateResume   
           IF NOT EXISTS (  
             SELECT 1  
             FROM TalentArbor.[DBO].CandidateResume WITH (NOLOCK)  
             WHERE CandidateID = @CandidateID  
             )  
           BEGIN  
            --insert  
            INSERT INTO TalentArbor.[dbo].CandidateResume (  
             ResumeLabel  
             ,ResumeContent  
             ,CreatedDate  
             ,CandidateID  
             ,CompanyID  
             )  
            SELECT ResumeLabel   
            ,ResumeContent  
            ,CreatedDate  
            ,@CandidateID  
            ,1  
            FROM [TalentArbor].dbo.CandidateResume WITH (NOLOCK)  
            WHERE CandidateID = @SACandidateID;  
  
            SET @ResumeID = IDENT_CURRENT('CandidateResume');  
           END  
  
           --Add DisplayCandidateResume   
           IF NOT EXISTS (  
             SELECT 1  
             FROM TalentArbor.[DBO].DisplayCandidateResume WITH (NOLOCK)  
             WHERE CandidateID = @CandidateID  
             )  
           BEGIN  
            --insert  
            INSERT INTO TalentArbor.[dbo].DisplayCandidateResume (  
             HTMLResumeContent  
             ,CandidateID  
             ,CompanyID  
             )  
            SELECT HTMLResumeContent   
            ,@CandidateID  
            ,1  
            FROM [TalentArbor].dbo.DisplayCandidateResume WITH (NOLOCK)  
            WHERE CandidateID = @SACandidateID;  
           END  
  
           -- ADD Candidate Availability  
           IF NOT EXISTS(SELECT 1 FROM TalentArbor.[dbo].[CandidateAvailability] WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
          BEGIN  
           INSERT INTO TalentArbor.[dbo].[CandidateAvailability]  
           (   
            AvailablityDate  
            ,AvailableWithIn  
            ,Comment  
            ,CandidateID  
            ,CompanyID  
           )   
           SELECT AvailablityDate  
            ,AvailableWithIn  
            ,Comment  
            ,CandidateID  
            ,1  
            FROM [TalentArbor].dbo.[CandidateAvailability] WITH (NOLOCK)  
            WHERE CandidateID = @SACandidateID;   
             
          END  
  
        -- Add Candidate Aditional Info.  
       IF NOT EXISTS (SELECT 1 FROM TalentArbor.[DBO].[CandidateNotes] WITH (NOLOCK) WHERE CandidateID = @CandidateID)  
       BEGIN  
        INSERT INTO TalentArbor.[DBO].[CandidateNotes] (CandidateID,Notes,CompanyID)  
        SELECT @CandidateID,  
            Notes,  
            1  
        FROM [TalentArbor].dbo.[CandidateNotes] WITH (NOLOCK)  
            WHERE CandidateID = @SACandidateID;           
       END  
  
  
       -- Submission Resume  
       IF NOT EXISTS (SELECT 1 FROM TalentArbor.[DBO].[SubmissionResume] WITH (NOLOCK) WHERE CandidateID = @CandidateID)  
       BEGIN  
  
       INSERT INTO TalentArbor.[DBO].[SubmissionResume]  
           ([CandidateID]  
           ,[FileName]  
           ,[FileExtension]  
           ,[FileType]  
           ,[FileContent]  
           ,[CreatedBy]  
           ,[CreatedDate]  
           ,[CompanyID])  
          SELECT   
           @CandidateID  
           ,a.[FileName]  
           ,a.FileExtension  
           ,a.FileType  
           ,a.FileContent  
           ,1  
           ,GETDATE()  
           ,1   
          FROM [TalentArbor].dbo.[SubmissionResume] a WITH (NOLOCK)  
            WHERE CandidateID = @SACandidateID;    
        END  
  
  
        --  Add Here Resume -> Skill , Education, Exeprience and Job title.  
       IF (@ResumeID > 0)  
       BEGIN  
        ---------------Add Candidate Skill9327796132  
        IF OBJECT_ID('tempdb.dbo.#CandSkills') IS NOT NULL  
        BEGIN  
        DROP TABLE #CandSkills;  
        END  
  
        SELECT CR.CandidateID, LTRIM(sm.SkillName) SkillName, SkillLevelID,LastUsed,YearsUsed  
            INTO #CandSkills  
            FROM [TalentArbor].[DBO].SkillMaster SM WITH (NOLOCK)  
            CROSS APPLY (Select SkillID,SkillsID,SkillLevelID,LastUsed,YearsUsed from [TalentArbor].[DBO].SkillDetail   WITH (NOLOCK) WHERE SkillID = SM.SkillID) sd   
            CROSS APPLY (SELECT SkillsID,ResumeID FROM [TalentArbor].[DBO].ResumeSkills WITH (NOLOCK) WHERE SkillsID = SD.SkillsID ) RS   
            CROSS APPLY (SELECT CandidateID, ResumeID FROM [TalentArbor].[DBO].CandidateResume WITH (NOLOCK) WHERE ResumeID = RS.ResumeID  ) CR   
          Where CR.CandidateID = @SACandidateID   
   
  
        IF EXISTS (Select 1 from #CandSkills)  
            BEGIN  
            DECLARE @SkillsID INT = 0   
              
            INSERT INTO ResumeSkills(ResumeID,CompanyID) VALUES(@ResumeID,1);   
  
            SET @SkillsID = IDENT_CURRENT('ResumeSkills');      
            IF @SkillsID > 0  
            BEGIN  
            Insert into SkillDetail(SkillsID  
            ,SkillID  
            ,SkillLevelID  
            ,LastUsed  
            ,YearsUsed  
            ,CompanyID)  
            SELECT @SkillsID, SM.SkillID, SkillLevelID, LastUsed, YearsUsed, 1   
            FROM #CandSkills T INNER JOIN SkillMaster SM WITH(NOLOCK) ON LTRIM(RTRIM(SM.SkillName)) = LTRIM(RTRIM(T.SkillName))  
            END  
            END  
  
  
        --add/update ResumeEducation  
        IF EXISTS(SElect 1 FROM [TalentArbor].[dbo].[ResumeEducation] RE WITH(NOLOCK)  
            INNER JOIN [TalentArbor].[dbo].CandidateResume CR WITH(NOLOCK)  
            ON RE.ResumeID = CR.ResumeID  
            Where CR.CandidateID = @SACandidateID)  
        BEGIN  
         INSERT INTO TalentArbor.[dbo].[ResumeEducation]  
           (   
          DegreeName  
         ,InstitutionName  
         ,EducationDetails  
         ,PassingYear  
         ,IsGraduate  
         ,Major  
         ,Minor  
         ,ResumeID  
         ,Address1  
         ,ZIPCodeID  
           )    
        Select DegreeName  
         ,InstitutionName  
         ,EducationDetails  
         ,PassingYear  
         ,ISNULL(IsGraduate,0)  
         ,Major  
         ,Minor  
         ,@ResumeID  
         ,Address1  
         ,ZIPCodeID  
         FROM [TalentArbor].[dbo].[ResumeEducation] RE WITH(NOLOCK)  
            INNER JOIN [TalentArbor].[dbo].CandidateResume CR WITH(NOLOCK)  
            ON RE.ResumeID = CR.ResumeID  
            Where CR.CandidateID = @SACandidateID;  
        END  
  
  
        --------- Add Resume Experience  
        IF EXISTS(SElect 1 FROM [TalentArbor].[dbo].ResumeExperiences RE WITH(NOLOCK)  
            INNER JOIN [TalentArbor].[dbo].CandidateResume CR WITH(NOLOCK)  
            ON RE.ResumeID = CR.ResumeID  
            INNER JOIN [TalentArbor].dbo.ExperienceDetail ED WITH(NOLOCK)   
            ON Ed.ExperiencesID = RE.ExperiencesID  
            Where CR.CandidateID = @SACandidateID)  
        BEGIN  
  
            Declare @ExperiencesID Int  = 0, @ExperienceDetailID INT  = 0, @JobTitleID int=0 ,@JobTitleText  VARCHAR(200)=NULL;  
  
            INSERT INTO TalentArbor.[dbo].ResumeExperiences ([ResumeID])  
          VALUES (@ResumeID)  
  
            SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences')   
  
            INSERT INTO TalentArbor.[dbo].[ExperienceDetail]  
           (   
           TotalYears  
          ,USExperience  
          ,Notes  
          ,ExperiencesID  
           )  
            SElect ED.TotalYears,  
            ED.USExperience,  
            ED.Notes,  
            @ExperiencesID  
         FROM [TalentArbor].[dbo].ResumeExperiences RE WITH(NOLOCK)  
            INNER JOIN [TalentArbor].[dbo].CandidateResume CR WITH(NOLOCK)  
            ON RE.ResumeID = CR.ResumeID  
            INNER JOIN [TalentArbor].dbo.ExperienceDetail ED WITH(NOLOCK)   
            ON Ed.ExperiencesID = RE.ExperiencesID  
            Where CR.CandidateID = @SACandidateID  
  
            SET @ExperienceDetailID = IDENT_CURRENT('ExperienceDetail');  
           
            ------- ADD to ExperienceJobTitle ---- Resume Exeperience with Job title.  
            IF Exists(Select 1 FROM [TalentArbor].[dbo].[ExperienceJobTitle] EJT WITH(NOLOCK)   
            INNER JOIN [TalentArbor].[dbo].JobTitleMaster JTM WITH(NOLOCK) ON EJT.JobTitleID=JTM.JobTitleID  
            INNER JOIN [TalentArbor].dbo.ExperienceDetail ED WITH(NOLOCK) ON Ed.ExperienceDetailID = EJT.ExperienceDetailID  
            INNER JOIN [TalentArbor].[dbo].ResumeExperiences RE WITH(NOLOCK) ON RE.ExperiencesID = ED.ExperiencesID  
            INNER JOIN [TalentArbor].[dbo].CandidateResume CR WITH(NOLOCK) ON RE.ResumeID = CR.ResumeID  
            Where CR.CandidateID = @SACandidateID  
             )  
            BEGIN  
            Select @JobTitleText = JTM.JobTitleText FROM [TalentArbor].[dbo].[ExperienceJobTitle] EJT WITH(NOLOCK)   
                INNER JOIN [TalentArbor].[dbo].JobTitleMaster JTM WITH(NOLOCK) ON EJT.JobTitleID=JTM.JobTitleID  
                INNER JOIN [TalentArbor].dbo.ExperienceDetail ED WITH(NOLOCK) ON Ed.ExperienceDetailID = EJT.ExperienceDetailID  
                INNER JOIN [TalentArbor].[dbo].ResumeExperiences RE WITH(NOLOCK) ON RE.ExperiencesID = ED.ExperiencesID  
                INNER JOIN [TalentArbor].[dbo].CandidateResume CR WITH(NOLOCK) ON RE.ResumeID = CR.ResumeID  
            Where CR.CandidateID = @SACandidateID    
  
            SELECT TOP 1 @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText=RTRIM(LTRIM(@JobTitleText))  
              IF(@JobTitleID=0)  
               BEGIN  
                INSERT INTO TalentArbor.[dbo].JobTitleMaster (JobTitleText)  
                 VALUES  (RTRIM(LTRIM(@JobTitleText)))  
                SET @JobTitleID = IDENT_CURRENT('JobTitleMaster')  
               END  
  
               IF(@JobTitleID > 0)  
               BEGIN  
                INSERT INTO TalentArbor.[dbo].[ExperienceJobTitle]  
                 (   
                JobTitleID  
                ,ExperienceDetailID  
                 )    
                VALUES   
                 (              
                @JobTitleID  
               ,@ExperienceDetailID  
                 )   
  
               END  
                  
                     
            END ------- End Resume Exeperience with Job title.  
  
  
  
  
        END; ---- End Resume Exeperience.  
  
  
       END; -- End to @ResumeID  
  
  
  
                                 END;  
                         END;  
                          
  
                             EXEC [TalentArbor].[dbo].[Usp_IU_CandidateMigrateTxn]  
                                  @CandidateMigrateTxnID = @CandidateMigrateTxnID,  
                                  @CandidateID = @SACandidateID,  
                                  @IsMoved = 1,  
                                  @SPCandidateID = @CandidateID;  
            
                     COMMIT TRANSACTION;  
  
                     SkipInsertCand:  
  
                     SET @min = @min + 1;  
                 END;  
  
     IF @@TRANCOUNT = 0  
                         BEGIN  
        SELECT 1;  
                         END;  
               
  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 BEGIN  
                     ROLLBACK TRANSACTION;  
                 END;  
             SELECT 0;  
     EXEC dbo.Usperrorhandling  
         END CATCH;  
     END;

GO

