CREATE PROCEDURE [USP_ML_I_AssessmentWithEmail_backup18Dec2024]  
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
                      
    IF (SELECT COUNT(1) FROM ResumeMatch TC WITH (NOLOCK)  
                                    WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
                                          AND Score > 50 and UserID = @UserID) <= 50  
     BEGIN  
     --select 'less than 50 Count'  
      INSERT INTO #tblReturn( CandidateID ,EndDate,IsInCooling ,UserID)  
                     SELECT top 50 TC.CandidateID,  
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
                                          and UserID = @UserID  
                                    ORDER BY Score DESC;  
  
        INSERT INTO #tblRMCand(CandidateID, UserID, Score)  
        SELECT TOP 50 TC.CandidateID, UserID, Score  
         FROM ResumeMatch TC WITH (NOLOCK)  
                                    WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
                                          AND UserID = @UserID  
            AND TC.CandidateID <> 640339  
                                    ORDER BY Score DESC;  
  
     END  
     ELSE  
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
                                          AND Score > 50 and UserID = @UserID;  
  
       INSERT INTO #tblRMCand(CandidateID, UserID)  
        SELECT  TC.CandidateID, UserID  
         FROM ResumeMatch TC WITH (NOLOCK)  
                                    WHERE TC.RequirementID = @RequirementID AND TC.Source = 'R'  
                                          AND Score > 50 and UserID = @UserID  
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
                     @MarketingBody VARCHAR(MAX)= '', @MarketingSubjectLine VARCHAR(MAX)= '',@FromEmailID INT= 0, @TemplateId int  = 113;  
					
					 
					IF DATENAME(WEEKDAY, getdate()) in  ('Monday', 'Wednesday','Friday')
					BEGIN
						SET @TemplateId = 113;
					END
					ELSE IF DATENAME(WEEKDAY, getdate()) in  ('Tuesday', 'Thursday','Saturday') 
					BEGIN
						SET @TemplateId = 128;
					END
	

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
  
  
                     SET @RequirementMarketingNoteText = REPLACE(REPLACE(REPLACE(REPLACE(@RequirementMarketingNoteText, '#UserName#', isnull(@UName, '')), '#UserEmail#', isnull(@FromEmail, '')), '#UserDirectPhone#',  
                                                                                                                                                                                                   CASE  
                                                                                                                                                                                                       WHEN @UWorkPhone IS NOT NULL  
                                                                                                                                                                                                            AND @UWorkPhone != '908-704-8843'  
                                                                                                                                                                                                       THEN '<b>Direct Phone : </b>'+ ISNULL(@UWorkPhone,'')  
                                                                                                                                                                                                         ELSE ''  
                                                                                                                                                                                                   END), '#ExtNo#', isnull(@UExt, ''));  
					SELECT 
						@SubjectLine = CASE WHEN @TemplateId = 128
							  THEN
									   REPLACE(REPLACE(@SubjectLine, '#JobTitle#',ISNULL(JTM.JobTitleText ,'')),'#RequirementLocation#',ISNULL(AD.MainAddress,'')  )   ---ISNULL(JTM.JobTitleText ,'')+' in '+ ISNULL(AD.CityName,'') +', '+ ISNULL(AD.StateShortName,'') + ' from Rangam.'
							  WHEN  @TemplateId = 113
								THEN
									   ISNULL(JTM.JobTitleText ,'')+' in '+ ISNULL(AD.CityName,'') +', '+ ISNULL(AD.StateShortName,'') + ' from Rangam.'  
								END
					  ,@MarketingBody = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@MarketingBody,'#RecruiterName#',isnull(@UName, '')) ,'#JobTitle#',ISNULL(JTM.JobTitleText,'')),'#ClientName#',''),'#RequirementLocation#',ISNULL(AD.MainAddress,''))
							,'#JobDescription#', 'https://careers.rangam.com/jobs/jobdetails/' + CAST(RM.RequirementID AS VARCHAR(20) ) ),'#RecruiterSignature#','<b>'+isnull(@UName, '')+'</b>')  
							   --, '#PhoneNo#','<b>908-704-8843</b>')  
							   , '#ExtNo#','-<b>'+isnull(@UExt, '')+'</b>')  
							   , '#UserDirectPhone#', CASE  
																	WHEN @UWorkPhone IS NOT NULL  
																				AND @UWorkPhone != '908-704-8843'  
																			THEN '<b>Direct Phone : </b>'+ ISNULL(@UWorkPhone,'')  
																			ELSE ''  
																		END)
								,'#JobType#', ISNULL(JT.JobTypeText,'')
																		)
								, '#RecruiterPhone#', CASE
                                                    WHEN @UWorkPhone IS NOT NULL
                                                        AND @UWorkPhone != '908-704-8843'
                                                    THEN '<b>'+ ISNULL(@UWorkPhone,'') +'</b>'
                                                    ELSE ''
                                                END)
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
                                  @CompanyID = 1;  
  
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

