CREATE PROCEDURE [Beta_usp_IU_OfferAccepted]      
--================================================      
-- Author  : Haresh Kyada      
-- Created On : 12/28/2018      
-- Description : insert or update offer accepted       
--Updated on : 24-8-2020 -Sweta Rana      
--Added new field IsCCTTraining in OfferAcceptedMaster--Request from Divya Bhatt to Track CCT training       
--Update : 4-2-2021      
--Added IsCCTTrainingReminderMailSent in OfferAccepted (Insert)       
--================================================        
/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.   UpdatedDate      UpdatedBy                   Description      
1.     16 Jan 2024         Ravisha        Change SP name Beta_usp_HiredSurvey_Notification_ToUser to       
                                          Beta_usp_HiredSurvey_Notification_ToUser_V2      
2.     13 June 2025        Sunil jadhav   for OnboardingExecutive changed logic with ClientHolding insted of ClientHoldingtxn     
3.    27 Oct 2025    Vaibhavi Raval Direct Hired - project status wrongly inserted on [EmploymentProjectStatusDetail] - fixed  
----------------------------------------------------------------------------------------------------*/      
@OfferAcceptedID                     INT           = 0,      
@OfferAcceptedStartDate              DATETIME      = NULL, -- Check for null as it is NOT NULL in DB      
@OfferAcceptedEndDate                DATETIME      = NULL,      
@BillRateFromClient                  NUMERIC(9, 2)  = 0,      
@PayRateToCandidate                  NUMERIC(9, 2)  = 0,      
@ActualBillRate                      NUMERIC(9, 2)  = 0,      
@PerDiemAmount                       NUMERIC(9, 2)  = NULL,      
@PayRateTypeID                       INT           = 0,      
@HiringStatusID                      INT           = 0,      
@ContractTypeID                      INT           = 0,      
@Comment                             VARCHAR(MAX) = NULL,      
@UserID                              INT           = 0,      
@SelectionID                         INT           = 0,      
@IsCommentUpdate                     BIT           = 0,      
@IsFirstTimeHire                     INT           = 0,      
@ClientAccountTypeID                 INT           = 0,      
@CompanyID                           TINYINT       = 0,      
@ReasonForNotHired                   INT           = 0,      
@IscctTraining       BIT           = 0      
,@ClientComments VARCHAR(MAX)=NULL      
,@IsDocumentComplete INT= 0      
,@IsCriminalComplete INT= 0      
,@IsDrugTestComplete INT= 0      
,@IsEmploymentComplete INT = 0      
,@IsEducationComplete  INT = 0      
--,@Commission decimal(9,2) = 0        
AS      
BEGIN      
         BEGIN TRY      
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
             DECLARE @OfferAcceptedTXNID INT= 0;      
             DECLARE @CandidateID INT= 0;      
             DECLARE @EmploymentMasterID INT= 0;      
             DECLARE @IsEmployee BIT= 0;      
             DECLARE @EmploymentOATXNID INT= 0;      
             DECLARE @ClientID INT= 0;      
             DECLARE @CreatedOrModifiedBy INT= 0;      
             ---------- Remove SET Statement when Approval by nikita. Commented on 28/06/2016       
             SET @CreatedOrModifiedBy = @UserID;      
             SET NOCOUNT ON;      
             DECLARE @ID INT;      
             DECLARE @MultipleSelectionID INT= 0;      
             DECLARE @IsNewOffer BIT= 0;      
             --BEGIN TRAN;      
             --MULTIPLE SELECTION LOG      
             EXEC [dbo].[Beta_usp_IU_MultipleSelection]      
                  0,      
                  7, -- Offer Accepted Action Id      
                  @UserID,      
                  @SelectionID,      
                  @CompanyID,      
                  @MultipleSelectionID OUTPUT;          
             --=================================      
             --==select  offerAcceptedTxn ID and Offer Accpeted ID      
             SELECT @OfferAcceptedID = OfferAcceptedID,      
                    @OfferAcceptedTXNID = OfferAcceptedTXNID      
           FROM OfferAcceptedTXN WITH (NOLOCK)      
             WHERE MultipleSelectionID = @MultipleSelectionID      
                   AND CompanyID = @CompanyID;       
             --===================================================      
         
             IF(@OfferAcceptedTXNID = 0)      
                 BEGIN      
                   IF(@OfferAcceptedID = 0)      
                         BEGIN      
                             IF(@OfferAcceptedStartDate IS NOT NULL)      
                                 BEGIN      
                                     INSERT INTO [dbo].OfferAcceptedMaster      
                                     (OfferAcceptedStartDate,      
                                      OfferAcceptedEndDate,      
                                      BillRateFromClient,      
                                      PayRateToCandidate,      
                                      ActualBillRate,      
                                      PayRateTypeID,      
                                      HiringStatusID,      
                                      ContractTypeID,      
                                      Comment,      
                                      CreatedBy,      
                                      CreatedDate,      
                                      ModifiedBy,      
                                      ModifiedDate,      
                                      CompanyID,      
                                      ReasonForNotHiredID,      
           IsCCTTraining,      
           IsCCTTrainingReminderMailSent      
           --Commission      
                                     )      
                                     VALUES      
                                     (@OfferAcceptedStartDate,      
                                      @OfferAcceptedEndDate,      
                                      @BillRateFromClient,      
                                      @PayRateToCandidate,      
                                      @ActualBillRate,      
                                      @PayRateTypeID,      
                                      @HiringStatusID,      
                                      @ContractTypeID,      
                                      @Comment,      
                                      @CreatedOrModifiedBy,      
                                      GETDATE(),      
                                      @CreatedOrModifiedBy,      
                                      GETDATE(),      
                                      @CompanyID,      
                                      @ReasonForNotHired,      
           @IscctTraining,      
           0      
           --@Commission      
                                     );      
                                     SET @ID = IDENT_CURRENT('OfferAcceptedMaster');      
                                     IF(@ID <> 0)      
                                         BEGIN      
                                             SET @IsNewOffer = 1;      
                                             INSERT INTO [dbo].OfferAcceptedTXN      
                                             (MultipleSelectionID,      
                                              OfferAcceptedID,      
                                              CompanyID      
                                             )      
                                             VALUES      
                                             (@MultipleSelectionID,      
                                              @ID,      
                                              @CompanyID      
                                             );      
                                             SET @OfferAcceptedTXNID = IDENT_CURRENT('OfferAcceptedTXN');       
                                               
           --insert onboarding executive user based on client      
           DECLARE @OnboardingExecutiveID INT=0      
      
           -- changes done by kruti tur       
           DECLARE @RequirementID INT=0      
           --       
           SELECT @OnboardingExecutiveID=CH.OnboardingExecutiveID,@RequirementID = RM.RequirementID      
FROM [dbo].OfferAcceptedMaster OAM WITH (NOLOCK)      
           LEFT OUTER JOIN [dbo].OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
           LEFT OUTER JOIN [dbo].MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
           INNER JOIN [dbo].Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID        
           INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID      
           INNER JOIN ClientMaster CLM  WITH (NOLOCK) ON CLM.ClientID = RM.ClientID       
           INNER JOIN ClientHolding CH WITH (NOLOCK) ON ch.ClientID = RM.ClientID       
          WHERE OAM.OfferAcceptedID = @ID      
           AND OAM.CompanyID=@CompanyID      
                
          DECLARE @NumberOfCaseAssign INT=0      
      
          SELECT @NumberOfCaseAssign=COUNT(0) FROM OnBoardingExecutiveTxn ONET WITH(NOLOCK)      
           INNER JOIN OnBoardingStatusTxn OBST WITH(NOLOCK)      
           ON OBST.OfferAcceptedID=ONET.OfferAcceptedID      
           inner join offeracceptedmaster oam WITH(NOLOCK)      
            ON oam.OfferAcceptedID=ONET.OfferAcceptedID                 
           WHERE OnBoardingStatusID=2 AND UserID=@OnboardingExecutiveID      
           AND HiringStatusID=1      
                 
          IF(@NumberOfCaseAssign>=10)--per onboarding execuitve only 10 case assign by default      
           BEGIN                  
             SELECT TOP 1  @OnboardingExecutiveID=CH.OnboardingExecutiveID      
             FROM [dbo].OfferAcceptedMaster OAM WITH (NOLOCK)      
             LEFT OUTER JOIN [dbo].OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
             LEFT OUTER JOIN [dbo].MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
             INNER JOIN [dbo].Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID        
             INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID      
             INNER JOIN ClientMaster CLM  WITH (NOLOCK) ON CLM.ClientID = RM.ClientID       
             --INNER JOIN ClientHoldingtxn CH WITH (NOLOCK) ON ch.ClientID = RM.ClientID       
    INNER JOIN ClientHolding CH WITH (NOLOCK) ON ch.ClientID = RM.ClientID     
             LEFT JOIN (SELECT ONET.UserID,ONET.OfferAcceptedID,ISNULL(COUNT(0),0) AS NumberOfCase FROM OnBoardingExecutiveTxn ONET WITH(NOLOCK)      
              INNER JOIN OnBoardingStatusTxn OBST WITH(NOLOCK)      
              ON OBST.OfferAcceptedID=ONET.OfferAcceptedID      
              WHERE OnBoardingStatusID=2      
              GROUP BY ONET.UserID,ONET.OfferAcceptedID      
              )Cases On cases.OfferAcceptedID=OAM.OfferAcceptedID AND cases.UserID=CH.OnboardingExecutiveID      
            WHERE OAM.OfferAcceptedID = @ID ----and ch.IsPrimary=0 AND CH.RoleID=26 --onboarding Executive      
            --AND HiringStatusID=1      
            AND OAM.CompanyID=@CompanyID AND ISNULL(NumberOfCase,0)<10      
      
           END      
                
          IF(@OnboardingExecutiveID>0)      
           BEGIN      
            INSERT INTO OnBoardingExecutiveTxn(UserID,OfferAcceptedID,CreatedBy,CreatedDate,CompanyID)      
            VALUES(@OnboardingExecutiveID,@ID,55,GETDATE(),@CompanyID)      
           END      
                 
           -- end of onboarding executive      
                 
                 
           END;      
      
                 
                                 END;      
                         END;   
                 END;      
             ELSE      
                 BEGIN      
                     UPDATE [dbo].OfferAcceptedMaster      
                       SET      
                           OfferAcceptedStartDate = @OfferAcceptedStartDate,      
                           OfferAcceptedEndDate = @OfferAcceptedEndDate,      
                           BillRateFromClient = @BillRateFromClient,      
                           PayRateToCandidate = @PayRateToCandidate,      
                           ActualBillRate = @ActualBillRate,      
                          PayRateTypeID = @PayRateTypeID,      
                           HiringStatusID = @HiringStatusID,      
                           ContractTypeID = @ContractTypeID,      
                           Comment = @Comment,      
                           ModifiedBy = @CreatedOrModifiedBy,      
                           ModifiedDate = GETDATE(),      
                           ReasonForNotHiredID = @ReasonForNotHired,      
         IsCCTTraining =@IscctTraining      
         --Commission = @Commission      
                     WHERE OfferAcceptedID = @OfferAcceptedID      
                           AND CompanyID = @CompanyID;      
                     SET @ID = @OfferAcceptedID;      
    END;      
          
             IF(@HiringStatusID = 3      
                AND @ID <> 0)      
                 BEGIN      
                     IF(EXISTS      
                       (      
                           SELECT 1      
                           FROM OnBoardingStatusTxn WITH (NOLOCK)      
                           WHERE OfferAcceptedID = @OfferAcceptedID      
                       ))      
                         BEGIN      
                             EXEC Beta_usp_IU_OnBoardingStatusTxn      
                                  @ID,      
                                  3,      
                                  @UserID,      
                                  @CompanyID;      
                         END;      
                 END;      
             ELSE      
                 BEGIN      
                     SET @ReasonForNotHired = NULL;      
                 END;      
      
          
             --====update record with releation       
         
             IF(@ID <> 0)      
                 BEGIN      
           
                     --FOR COMMENTS LOGS      
                     IF NOT EXISTS      
                     (      
                         SELECT 1      
                         FROM OfferAcceptedCommentTxn WITH (NOLOCK)      
                         WHERE OfferAcceptedID = @ID      
                               AND CompanyID = @CompanyID      
                               AND Comments = @Comment      
                     ) and @Comment IS NOT NULL      
                         BEGIN      
                             INSERT INTO OfferAcceptedCommentTxn      
                             (Comments,      
                              OfferAcceptedID,      
                              CreatedBy,      
                              CreatedDate,      
                              CompanyID      
                             )      
                             VALUES      
                             (@Comment,      
                              @ID,      
                              @CreatedOrModifiedBy,      
                              GETDATE(),      
                              @CompanyID      
                             );      
                         END;      
                     ELSE      
                         BEGIN      
                             IF NOT EXISTS      
                             (      
                                 SELECT 1      
                                 FROM OfferAcceptedCommentTxn WITH (NOLOCK)      
                                 WHERE OfferAcceptedID = @ID      
                                       AND CompanyID = @CompanyID      
                             ) and @Comment IS NOT NULL      
BEGIN      
                                     INSERT INTO OfferAcceptedCommentTxn      
                                     (Comments,      
                                      OfferAcceptedID,      
                                      CreatedBy,      
                                      CreatedDate,      
                                      CompanyID      
                                     )      
                                     VALUES      
                                     (@Comment,      
                                      @ID,      
                                      @CreatedOrModifiedBy,      
                                      GETDATE(),      
                                      @CompanyID      
                                     );      
                                 END;      
                         END;      
                     --END OF COMMENTS LOGS      
                     --FOR EMPLOYMENTMASTER       
      
                     SELECT @CandidateID = SS.CandidateID,      
                            @ClientID = rm.ClientID      
                     FROM Selection SS WITH (NOLOCK)      
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID      
                     WHERE Ss.SelectionID = @SelectionID      
                           AND SS.CompanyID = @CompanyID;      
       
                  SELECT @EmploymentMasterID = EmploymentMasterID      
                     FROM EmploymentMaster EM WITH (NOLOCK)      
                     WHERE EM.CandidateID = @CandidateID      
                           AND CompanyID = @CompanyID;      
      
       IF(@HiringStatusID = 2)      
                         BEGIN      
                             SET @IsEmployee = 1;      
                         END;      
                     IF(@EmploymentMasterID = 0)      
                         BEGIN      
                             INSERT INTO [dbo].EmploymentMaster      
                             (CandidateID,      
                              QB_Employee_Id,      
                              EmployeeName,      
                              CompanyID,      
                              PayrollConsultantName      
                             )      
                         SELECT CM.CandidateID,      
                                           NULL,      
                                           CONCAT(REPLACE(LTRIM(RTRIM(UPPER(CM.LastName))), CHAR(160), ''), ', ', REPLACE(LTRIM(RTRIM(UPPER(CM.FirstName))), CHAR(160), '')),      
                                           @CompanyID,      
                                           CONCAT(REPLACE(LTRIM(RTRIM(UPPER(CM.LastName))), CHAR(160), ''), ', ', REPLACE(LTRIM(RTRIM(UPPER(CM.FirstName))), CHAR(160), ''))      
                                    FROM CandidateMaster CM WITH (NOLOCK)      
                                    WHERE CM.CandidateID = @CandidateID      
                                          AND CompanyID = @CompanyID;      
                             SET @EmploymentMasterID = IDENT_CURRENT('EmploymentMaster');      
                         END;      
      
                     --empaloye offer accepted txn      
      
       IF(NOT EXISTS      
                       (      
                           SELECT 1      
                           FROM dbo.EmploymentOfferAcceptedTXN WITH (NOLOCK)      
                           WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID      
                                 AND CompanyID = @CompanyID      
                       ))      
                         BEGIN   ------------  Insert       
                             INSERT INTO [dbo].EmploymentOfferAcceptedTXN      
                             (EmploymentMasterID,      
                              OfferAcceptedTXNID,      
                              IsEmployee,      
                              CompanyID      
                             )      
                             VALUES      
             (@EmploymentMasterID,      
                              @OfferAcceptedTXNID,      
                              @IsEmployee,      
                              @CompanyID      
                             );      
                             SET @EmploymentOATXNID = IDENT_CURRENT('EmploymentOfferAcceptedTXN');      
                         END;      
                     ELSE      
                         BEGIN      
                             UPDATE [dbo].EmploymentOfferAcceptedTXN      
                               SET      
                                   EmploymentMasterID = @EmploymentMasterID,      
                                   OfferAcceptedTXNID = @OfferAcceptedTXNID,      
                                   IsEmployee = @IsEmployee      
                             WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID      
                   AND CompanyID = @CompanyID;      
                             SELECT @EmploymentOATXNID = EmploymentOATXNID      
                             FROM [dbo].EmploymentOfferAcceptedTXN      
                             WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID;      
                         END;      
           
           
                     ---======SOURCEPROS FINANCE BILL RATE EFFECT --==========================================================      
                     -------------Add Billrate In CandidateEffectiveBillRate Table For Source Pros Finance -------Added By Shailesh Desai      
      
                     IF(@HiringStatusID = 2)      
                         BEGIN      
                             IF @EmploymentMasterID IS NOT NULL      
                                AND @EmploymentMasterID > 0      
                                 BEGIN      
                                     IF(NOT EXISTS      
                                       (      
                                           SELECT 1      
                                           FROM CandidateEffectiveBillRate WITH (NOLOCK)      
                                           WHERE EmploymentMasterID = @EmploymentMasterID      
                                                 AND EmploymentOATXNID = @EmploymentOATXNID      
                                                 AND QBTPayRollTypeID = 9      
                                                 AND CompanyID = @CompanyID      
                                       ))      
                                         BEGIN      
                                             DECLARE @FinanceClientID INT= 0;      
                                             SET @FinanceClientID =      
                                             (      
                                                 SELECT TOP 1 FinanceClientID      
                                                 FROM FinanceSourceProsClientMapping WITH (NOLOCK)      
                                                 WHERE ClientID = @ClientID      
                                                       AND CompanyID = @CompanyID      
                                             );      
                                             IF @FinanceClientID > 0      
                                                 BEGIN      
                                                     INSERT INTO [dbo].[CandidateEffectiveBillRate]      
                                                     ([EmploymentMasterID],      
                                                      [QBTPayRollTypeID],      
                                                      [EffectiveBillRate],      
                                                      [EffectiveDate],      
                                                      [Notes],      
                                                      [CreatedBy],      
                                                      [CreatedDate],      
                                                      EmploymentOATXNID,      
                                                      ClientID,      
                                   CompanyID      
                                                     )      
                                                     VALUES      
                                                     (@EmploymentMasterID,      
                                                      9,      
                                                      @BillRateFromClient,      
                                                      @OfferAcceptedStartDate,      
                                                      'System Migrated Bill Rate from SP',      
                                                      @CreatedORModifiedBy,      
                                                      GETDATE(),      
                                                      @EmploymentOATXNID,      
                                                      @FinanceClientID,      
                                                      @CompanyID      
                                  );      
                                                     DECLARE @CandidateEffectiveBillRateID INT= 0;      
                                                     SET @CandidateEffectiveBillRateID = IDENT_CURRENT('CandidateEffectiveBillRate');      
                                                     INSERT INTO CandidateEffectiveBillRateCommentTxn      
                                                     (CandidateEffectiveBillRateID,      
                                                      EffectiveBillRate,      
                                                      EffectiveDate,      
                                                      Notes,      
                                                      CreatedBy,      
                                                      CreatedDate,      
                                                      CompanyID      
                                                     )      
                                                            SELECT @CandidateEffectiveBillRateID,      
                                                                   @BillRateFromClient,      
                                       @OfferAcceptedStartDate,      
                                                                   'System Migrated Bill Rate from SP',      
                                                                   @CreatedORModifiedBy,      
                                                                   GETDATE(),      
                                                                   @CompanyID;      
                                                 END;      
                                         END;      
                  END;      
                         END;      
                     -------------------- Add Billrate In CandidateEffectiveBillRate --------------------      
                     ---======SOURCEPROS FINANCE BILL RATE EFFECT --==========================================================      
                     ---== Set Project Status ID Current when moves in HIRED --============================      
                     IF(@IsEmployee = 1)      
                         BEGIN      
                             IF(NOT EXISTS      
                               (      
                                   SELECT 1      
                                   FROM EmploymentProjectStatusDetail WITH (NOLOCK)      
                                   WHERE EmploymentOATXNID = @EmploymentOATXNID      
                                         AND CompanyID = @CompanyID      
                               ))      
                                 BEGIN      
                                     INSERT INTO [dbo].[EmploymentProjectStatusDetail]      
                                     ([EmploymentProjectStatusMasterID],      
                                      [EmploymentOATXNID],      
                                      CompanyID      
                                     )      
   VALUES      
                                     (CASE WHEN @ContractTypeID = 7 THEN  15 ELSE 1 END, -- SET CURRENT PROJECT IF OTHER THAN DIRECT HIRED         
                                      @EmploymentOATXNID,      
                                      @CompanyID      
                                     );      
                                 END;      
                         END;        
                     --===============================================================================      
                     IF(NOT EXISTS      
                       (      
                           SELECT 1      
                           FROM [dbo].OfferAcceptedPerDiem WITH (NOLOCK)      
                           WHERE OfferAcceptedID = @OfferAcceptedID      
                                 AND CompanyID = @CompanyID      
                       ))      
                         BEGIN      
                             IF(@PerDiemAmount IS NOT NULL)      
                                 BEGIN      
                                     INSERT INTO [dbo].OfferAcceptedPerDiem      
                                     (OfferAcceptedID,      
                                      PerDiemAmount,      
                                      CompanyID      
                                     )      
                                     VALUES      
                                     (@ID,      
                                      @PerDiemAmount,      
                                      @CompanyID      
                                     );      
                                 END;      
                         END;      
                     ELSE      
                         BEGIN      
                             UPDATE [dbo].OfferAcceptedPerDiem      
                               SET      
                                   OfferAcceptedID = @ID,      
                                   PerDiemAmount = @PerDiemAmount      
                             WHERE OfferAcceptedID = @OfferAcceptedID      
                                   AND CompanyID = @CompanyID;      
                         END;      
                 END;      
         
         
             ----========Single Selection===============================      
             EXEC [dbo].[Beta_usp_IU_SingleSelection]      
                  7, -- Offere Accepetd Action Id      
                  @SelectionID,      
                  @CompanyID;      
             ----========================================================      
             --transaction log for action taken by       
             EXEC [dbo].[Beta_Usp_IU_SelectionUserLogTxn]      
                  @SelectionID,      
                  @UserID,      
                  7, -- Offere Accepetd Action Id      
                  @HiringStatusID,      
                  @CompanyID;      
          
             ---====SET First Time internal Email to user for offer accpeted to on borading move notification      
             IF @IsNewOffer = 1      
                 BEGIN      
                     EXEC Beta_usp_Insert_OfferAccepetd_Notification_ToUser      
                          @SelectionID,      
                          @UserID,      
                          1       , -- first time offer in pending email to internal      
                          @ClientAccountTypeID,      
                          @CompanyID;      
           
     ---- Insert Email For Client Hardware request       
     -- EXEC Beta_usp_Insert_ContactClientITForHardware_Notification_ToUser      
     --                     @SelectionID,      
     --                     @UserID,                               
     --                     @ClientAccountTypeID,      
     --                     @CompanyID;      
                 END;      
      
             --referral Email to internal       
             IF(@IsFirstTimeHire = 0      
                OR (@IsFirstTimeHire != 2 --hired       
                    AND @IsFirstTimeHire <> @HiringStatusID))      
      BEGIN      
                     IF(@HiringStatusID = 2) --hired      
                         BEGIN      
                             EXEC Beta_usp_Insert_OfferAccepetd_Notification_ToUser      
                                  @SelectionID,      
                                  @UserID,      
                                  2        , -- first time referral email to internal user      
                                  @ClientAccountTypeID,      
                                  @CompanyID;      
                             EXEC Beta_usp_Insert_OfferAccepetd_Notification_ToUser      
                                  @SelectionID,      
                                  @UserID,      
                                  3        , -- Offer Accpeted EMail to user      
                                  @ClientAccountTypeID,      
                                  @CompanyID;      
      
        ----Added By Shailesh Desai For User Survey ON 17 March 2020      
       EXEC Beta_usp_HiredSurvey_Notification_ToUser_V2      
          @SelectionID,      
                                  @UserID,      
                                  @ClientAccountTypeID,      
                                  @CompanyID,      
          NULL;      
                         END;      
                 END;      
          ---===ENd of EMail      
             --SELECT @EmploymentOATXNID AS EmploymentOATXNID, @ID As OfferAcceptedID, @ClientID As ClientID      
      
    --Insert Client Update Comments AND Updates      
    IF(NOT EXISTS(SELECT 1 FROM OfferAcceptedClientUpdateTxn WITH(NOLOCK) WHERE OfferAcceptedID=@ID AND CompanyID=@CompanyID))      
    BEGIN      
     INSERT INTO OfferAcceptedClientUpdateTxn(      
       OfferAcceptedID      
       ,CompanyID      
       ,IsDocumentComplete      
       ,IsCriminalComplete      
       ,IsDrugTestComplete      
       ,IsEmploymentComplete      
       ,IsEducationComplete)      
      VALUES(      
       @ID      
       ,@CompanyID      
       ,@IsDocumentComplete      
       ,@IsCriminalComplete      
       ,@IsDrugTestComplete      
       ,@IsEmploymentComplete      
       ,@IsEducationComplete      
       )      
    END      
   ELSE      
    BEGIN      
     UPDATE OfferAcceptedClientUpdateTxn SET      
      IsDocumentComplete=@IsDocumentComplete      
      ,IsCriminalComplete=@IsCriminalComplete      
      ,IsDrugTestComplete=@IsDrugTestComplete      
      ,IsEmploymentComplete=@IsEmploymentComplete      
      ,IsEducationComplete=@IsEducationComplete      
     WHERE OfferAcceptedID=@ID AND CompanyID=@CompanyID      
    END      
--          
      
      
         IF NOT EXISTS      
                     (      
                         SELECT 1      
                         FROM OfferAcceptedClientCommentTxn WITH (NOLOCK)      
                         WHERE OfferAcceptedID = @ID      
        AND CompanyID = @CompanyID      
                               AND ClientComments = @ClientComments      
                     ) and len(isnull(@ClientComments,''))>0      
                         BEGIN      
                             INSERT INTO OfferAcceptedClientCommentTxn      
                             (ClientComments,      
                              OfferAcceptedID,      
                              CreatedBy,      
                              CreatedDate,      
                              CompanyID      
                             )      
             VALUES      
                             (@ClientComments,      
                              @ID,      
                              @CreatedOrModifiedBy,      
                              GETDATE(),      
                              @CompanyID      
                             );      
                         END;      
                     ELSE      
                         BEGIN      
                             IF NOT EXISTS      
                             (      
                                 SELECT 1      
                                 FROM OfferAcceptedClientCommentTxn WITH (NOLOCK)      
                                 WHERE OfferAcceptedID = @ID      
                                       AND CompanyID = @CompanyID      
                             ) and len(isnull(@ClientComments,''))>0      
                                 BEGIN      
                                     INSERT INTO OfferAcceptedClientCommentTxn      
                                     (ClientComments,      
                                      OfferAcceptedID,      
                                      CreatedBy,      
                                      CreatedDate,      
                                      CompanyID      
                                     )      
                                     VALUES      
                                     (@ClientComments,      
                                      @ID,      
                                      @CreatedOrModifiedBy,      
                                      GETDATE(),      
                                      @CompanyID      
                                     );      
                                 END;      
                         END;                           
    --end of the Client Update Comments      
      
             SELECT @ID AS OfferAcceptedID;      
            -- COMMIT TRAN;      
             SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
             --ROLLBACK TRAN;      
         END CATCH;      
  END;

GO

