
CREATE PROCEDURE [Beta_usp_IU_Submission_RTR]  
   
--============================  
--Author  : Haresh Kyada  
--Created On : 03/06/2019  
--Description : update submission record based on CRA mail send to candidate and candidate is agree for RTR  
--Parameters : EXEC  [dbo].[Beta_usp_IU_Submission_RTR]   
  
--  SrNo	Updated Date	Updated By			Desc  
--	1		25 OCT 2023		Shailesh Desai		Added Condition When Candidate is in > Submission stage they do not back to Submission When Filled CRA  
--	2		22 Apr 2025		Vaibhavi Raval		Replace SP-ATS URL -> TA-ATS URL     
--========================================  
@SelectionID   INT         = 0,  
@ProspectiveID INT         = 0,  
@SubmissionID  INT         = 0,  
@CandidateID   INT         = 0,  
@RequirementID INT         = 0,  
@Birthdate     DATETIME    = NULL,  
@IsRTS         BIT         = 0,  
@ConfirmedDOB  VARCHAR(10) = NULL,  
@CompanyID     TINYINT     = 0  
--@DisabilityID INT = 0  
--,@VeteranServeID INT = 0  
--,@EthnicityID INT = 0  
--,@HumanRaceID INT = 0  
--,@GenderID INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
             SET NOCOUNT ON;  
             DECLARE @ProspectiveUserID INT, @MultipleSelectionID INT= 0, @BillRate DECIMAL= 0.00, @PayRate DECIMAL= NULL, @PayRateTypeID INT= NULL, @SubmissionStatus INT= 1; --as old process/Pending  
  
             SELECT @ProspectiveUserID = Ms.UserID,  
                    @PayRate = PM.Amount,  
                    @PayRateTypeID = PM.PayRateID  
             FROM MultipleSelection MS WITH (NOLOCK)  
                  INNER JOIN ProspectiveTXN PT WITH (NOLOCK) ON PT.MultipleSelectionID = Ms.MultipleSelectionID  
                  INNER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = PT.ProspectiveID  
             WHERE PT.ProspectiveID = @ProspectiveID  
                   AND PT.CompanyID = @CompanyID;  
             BEGIN TRAN;  
             --MULTIPLE SELECTION LOG  
             DECLARE @MaxActionTaken INT= 0;  
             SET @MaxActionTaken =  
             (  
                 SELECT ActionID  
                 FROM SingleSelection  
                 WHERE SelectionID = @SelectionID  
             );  
             IF @MaxActionTaken <= 3  
                 BEGIN  
                     EXEC [dbo].[Beta_usp_IU_MultipleSelection]  
                          0,  
                          3, -- Submission Action Id  
                          @ProspectiveUserID,  
                          @SelectionID,  
                          @CompanyID,  
                          @MultipleSelectionID OUTPUT;  
                     IF @SubmissionID = 0  
                         BEGIN  
                             IF NOT EXISTS  
                             (  
                                 SELECT 1  
                                 FROM SubmissionTXN WITH (NOLOCK)  
                                 WHERE MultipleSelectionID = @MultipleSelectionID  
                                       AND CompanyID = @CompanyID  
                             )  
                                 BEGIN  
                                     IF(NOT EXISTS  
                                       (  
                                           SELECT 1  
                                           FROM dbo.SubmissionMaster  
                                           WHERE SubmissionID = @SubmissionID  
                                                 AND CompanyID = @CompanyID  
                                       ))  
                                         BEGIN  
                                             INSERT INTO [dbo].[SubmissionMaster]  
                                             (BillRateFromClient,  
                                              PayRateToCandidate,  
                                              PayRateTypeID,  
                                              SubmissionStatus,  
                                              IsReadyForBackgroundCheck,  
                                              IsReadyForDrugTest,  
                                              IsRTS,  
                                              CompanyID  
                                             )  
                                             VALUES  
                                             (@BillRate,  
                                              @PayRate,  
                                              @PayRateTypeID,  
                                              @SubmissionStatus,  
                                              0,  
                                              0,  
                                              @IsRTS,  
                                              @CompanyID  
                                             );  
                                             SET @SubmissionID = IDENT_CURRENT('SubmissionMaster');  
                                             INSERT INTO [dbo].SubmissionTXN  
                                             (MultipleSelectionID,  
                                              SubmissionID,  
                                              CompanyID  
                                             )  
                                             VALUES  
                                             (@MultipleSelectionID,  
                                              @SubmissionID,  
                                              @CompanyID  
                                             );  
                                         END;  
                                 END;  
                         END;  
                     ELSE  
                         BEGIN  
                             UPDATE [dbo].[SubmissionMaster]  
                               SET  
                                   IsRTS = @IsRTS  
                             WHERE SubmissionID = @SubmissionID  
                                   AND CompanyID = @CompanyID;  
                         END;  
                 END;  
             ELSE  
                 BEGIN  
                     UPDATE [dbo].[SubmissionMaster]  
                       SET  
                           IsRTS = @IsRTS  
                     WHERE SubmissionID = @SubmissionID  
                           AND CompanyID = @CompanyID;  
                 END;  
             IF @IsRTS = 1  
                 BEGIN  
                     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM SingleSelection SS WITH (NOLOCK)  
                         WHERE ActionID <= 3  
                               AND SelectionID = @SelectionID  
                               AND CompanyID = @CompanyID  
                     )  
                         BEGIN  
                             DECLARE @Time DATETIME= GETDATE();  
                             INSERT INTO [dbo].CloudNotification  
                             (IsSend,  
                              UserID,  
                              CandidateID,  
                              CandidateName,  
                              RequirementID,  
                              RequirementCode,  
                              NotificationRequestDateTime,  
                              NotificationID,  
                              CompanyID  
                             )  
                                    SELECT DISTINCT  
                                           0 AS IsSend,  
                                           xx.UserId UserId,  
                                           CM.CandidateID,  
                                           ISNULL(CM.FirstName, '')+' '+ISNULL(CM.LastName, '') AS CandidateName,  
                                           RM.RequirementID,  
                                           RM.RequirementCode,  
                                           @Time,  
                                           4 AS NotificationID,  
                                           @CompanyID  
                                    FROM [dbo].Selection S WITH (NOLOCK)  
                                         INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID  
                                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                                         INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                                         LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID  
                                                                                             AND IsRequirementAssignedActive = 1  
                                         CROSS APPLY  
                                    (  
                                        SELECT UT.TokenID,  
                                               UT.UserId  
                                        FROM UserTokenTxn UT WITH (NOLOCK)  
                                             INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID  
                                                                                       AND um.IsActive = 1  
                                                                                       AND (RUT.TeamLead = UM.UserID  
                                                                                            OR RAT.UserID = UM.UserID)  
                                                                                       AND um.CompanyID = @CompanyID  
                                    ) xx  
                                    WHERE S.SelectionID = @SelectionID  
                                          AND S.CompanyID = @CompanyID;  
  
                             -- Notification for Resume Review ---  
                             DECLARE @FinaleURL VARCHAR(255), @url VARCHAR(255)= '',@SourceProsUrl VARCHAR(500) = NULL;  
                             --SELECT @url = KeyValue  
                             --FROM AppConfig WITH (NOLOCK)  
                             --WHERE CompanyID = @CompanyID  
                             --      AND KeyText = 'SiteURL';
							 SELECT @SourceProsUrl = KeyValue    
				 FROM AppConfig    
				WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';


                             SET @FinaleURL = @SourceProsUrl + 'TalentManagement/Stages/Submission?selid='+RTRIM(LTRIM(STR(@SelectionID)))+'&cid='+RTRIM(LTRIM(STR(@CandidateID)))+'&rid='+RTRIM(LTRIM(STR(@RequirementID)))+'&aid=3';  
                             --for cloud notification resume review on submission                
                             INSERT INTO [dbo].CloudNotification  
                             (IsSend,  
                              UserID,  
                              CandidateID,  
                              CandidateName,  
                              RequirementID,  
                              RequirementCode,  
                              NotificationRequestDateTime,  
                              NotificationID,  
                              NotificationOpenUrl,  
                              CompanyID  
                             )  
                                    SELECT DISTINCT  
                                           0 AS IsSend,  
                                           xx.UserId UserId,  
                                           CM.CandidateID,  
                                           ISNULL(CM.FirstName, '')+' '+ISNULL(CM.LastName, '') AS CandidateName,  
                                           RM.RequirementID,  
                                           RM.RequirementCode,  
                                           @Time,  
                                           14 AS NotificationID,  
                                           @FinaleURL,  
                                           @CompanyID  
                                    FROM [dbo].Selection S WITH (NOLOCK)  
                                         INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID  
                                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                                         INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                                  CROSS APPLY  
                                    (  
                                        SELECT UT.TokenID,  
                                               UT.UserId  
                                        FROM UserTokenTxn UT WITH (NOLOCK)  
                                             INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID  
                                                                                       AND um.IsActive = 1  
                                                                                       AND (RUT.TeamLead = UM.UserID  
                                                                                            OR rut.AccountManager = UM.UserID  
                                                                                            AND UM.CompanyID = @CompanyID)  
                                    ) xx  
                                    WHERE S.SelectionID = @SelectionID  
                                          AND S.CompanyID = @CompanyID;  
  
  
                             -- END Notification for Resume Review ---    
  
                         END;  
                 END;  
      
             ----========Single Selection===============================  
             IF @MaxActionTaken <= 3  
     BEGIN  
     EXEC [dbo].[Beta_usp_IU_SingleSelection]  
        3, -- Submission Action Id  
        @SelectionID,  
        @CompanyID;  
     END  
             ----========================================================  
             --Update Candidate Birthdate  
             IF @Birthdate IS NOT NULL  
                 BEGIN  
                     IF(EXISTS  
                       (  
                           SELECT 1  
                           FROM vw_HiredCandidateList Vw WITH (NOLOCK)  
                           WHERE VW.CandidateID = @CandidateID  
                       ))  
                         BEGIN  
                             INSERT INTO HiredCandidateLog  
                             (CandidateID,  
                              Birthdate,  
                              FromTab,  
                              CreatedBy,  
                              CreatedDate  
                             )  
                             VALUES  
                             (@CandidateID,  
                              CONVERT( VARCHAR(20), @Birthdate),  
                              'RTR Update BirthDate',  
                              55,  
                              GETDATE()  
                             );  
                         END;  
                     UPDATE CandidateMaster  
                       SET  
                           Birthdate = @Birthdate  
                     WHERE CandidateID = @CandidateID  
                           AND CompanyID = @CompanyID;  
                 END;  
       
   ----Added Code  By shailesh Desai for Insert Candidate Details On 19 May 2023  
   --IF(@GenderID > 0)  
   --BEGIN  
   -- IF NOT EXISTS(SELECT 1 FROM CandidateGenderTxn WHERE CandidateID=@CandidateID)  
   --  BEGIN  
   --      INSERT INTO CandidateGenderTxn(  
   --       CandidateID,  
   --    GenderID)  
   --       VALUES(  
   --       @CandidateID,  
   --       @GenderID)  
   --  END  
   --  ELSE  
   --  BEGIN  
   --      UPDATE CandidateGenderTxn   
   --         SET   
   --             GenderID =@GenderID  
   --         where CandidateID=@CandidateID  
   --     END  
   --END  
  
   --IF(@EthnicityID > 0)  
   --BEGIN  
   -- IF NOT EXISTS(SELECT 1 FROM CandidateEthnicityTxn WHERE CandidateID=@CandidateID)  
   --  BEGIN  
   --      INSERT INTO CandidateEthnicityTxn(  
   --       CandidateID,  
   --    EthnicityID)  
   --       VALUES(  
   --       @CandidateID,  
   --       @EthnicityID)  
   --  END  
   --  ELSE  
   --  BEGIN  
   --      UPDATE CandidateEthnicityTxn   
   --         SET   
   --             EthnicityID =@EthnicityID  
   --         where CandidateID=@CandidateID  
   --     END  
   --END  
  
   --IF(@HumanRaceID > 0)  
   --BEGIN  
   -- IF NOT EXISTS(SELECT 1 FROM CandidateRaceTxn WHERE CandidateID=@CandidateID)  
   --  BEGIN  
   --      INSERT INTO CandidateRaceTxn(  
   --       CandidateID,  
   --    HumanRaceID)  
   --       VALUES(  
   --       @CandidateID,  
   --       @HumanRaceID)  
   --  END  
   --  ELSE  
   --  BEGIN  
   --      UPDATE CandidateRaceTxn   
   --         SET   
   --             HumanRaceID =@HumanRaceID  
   --         where CandidateID=@CandidateID  
   --     END  
   --END  
  
   --IF(@DisabilityID > 0)  
   --BEGIN  
   -- IF NOT EXISTS(SELECT 1 FROM CandidateDisabilityTxn WHERE CandidateID=@CandidateID)  
   --  BEGIN  
   --      INSERT INTO CandidateDisabilityTxn(  
   --       CandidateID,  
   --    DisabilityID)  
   --       VALUES(  
   --       @CandidateID,  
   --       @DisabilityID)  
   --  END  
   --  ELSE  
   --  BEGIN  
   --      UPDATE CandidateDisabilityTxn   
   --         SET   
   --             DisabilityID =@DisabilityID  
   --         where CandidateID=@CandidateID  
   --     END  
   --END  
  
   --IF(@VeteranServeID > 0)  
   --BEGIN  
   -- IF NOT EXISTS(SELECT 1 FROM CandidateVeteranServeTxn WHERE CandidateID=@CandidateID)  
   --  BEGIN  
   --      INSERT INTO CandidateVeteranServeTxn(  
   --       CandidateID,  
   --    VeteranServeID)  
   --       VALUES(  
   --       @CandidateID,  
   --       @VeteranServeID)  
   --  END  
   --  ELSE  
   --  BEGIN  
   --      UPDATE CandidateVeteranServeTxn   
   --         SET   
   --             VeteranServeID =@VeteranServeID  
   --         where CandidateID=@CandidateID  
   --     END   
   --END      
  
   --          --=================================  
             EXEC Beta_usp_Get_CRA_Notification_ToCandidate  
                  @SelectionID,  
                  @ConfirmedDOB,  
                  @CompanyID;  
             COMMIT TRAN;  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
             ROLLBACK TRAN;  
         END CATCH;  
     END;

GO

