
CREATE PROCEDURE [dbo].[Beta_Usp_IU_Assessment_With_Email]              
-- =============================================              
-- Author  : HARESH KYADA              
-- Create date : 11-10-2018              
-- Description : Insert EmailToCandidate FROM ASSESMENT               
-- Parameters : Exec [Beta_Usp_IU_Assessment_With_Email] 0,'sandippatel@rangam.com','test','test',1,12452,11254,23              
-- =============================================              
-- Add the parameters for the stored procedure here              
/*            
Srno.           UpdatedBy   UpdatedDate     Comment            
--1.    Brijesh    10/01/2024    insert data in EmailToCandidateTemplateTxn and update the email body accordingly        
--2.    Brijesh    11/18/2024    prevent emails to flagged candidates       
--3. Srishti Gaur 21/11/2024  fix for mail not sending    
*/            
@FromEmailID     INT          = 0,              
@EmailTo         VARCHAR(MAX) = NULL,              
@EmailSubject    VARCHAR(MAX) = NULL,              
@EmailBody       NVARCHAR(MAX) = NULL,              
@EmailSentTypeID INT          = 0,              
@CandidateIDs    VARCHAR(MAX) = NULL,              
@RequirementID   INT          = 0,              
@PriorityID      INT          = 0,              
@UserID          INT          = 0,              
@CompanyID       TINYINT      = 0              
AS              
     BEGIN              
         BEGIN TRY              
             -- SET NOCOUNT ON added to prevent extra result sets from              
              
             SET NOCOUNT ON;              
             DECLARE @EmailToCandidateID INT= 0;              
             DECLARE @CandidateID INT= NULL;              
             DECLARE @min INT;              
             DECLARE @max INT;              
             IF(@PriorityID = 0 OR @PriorityID IS NULL)              
                 BEGIN              
                     SET @PriorityID = 4; --defualt 4 from requirement              
                 END;              
             IF OBJECT_ID('tempdb..#TempCandidate') IS NOT NULL              
                 BEGIN              
                     DROP TABLE #TempCandidate;              
                 END;              
             CREATE TABLE #TempCandidate              
             (rowId           INT IDENTITY,              
              CandidateID     INT,              
              EmpEndDate      DATETIME NULL,              
              IsCoolingPeriod BIT              
             );              
             DECLARE @ClientCoolingOffPeriod INT;              
             DECLARE @ClientID INT;              
             SELECT @ClientCoolingOffPeriod = cm.CoolingOffPeriod,              
                    @ClientID = cm.ClientID              
             FROM RequirementMaster rm WITH (NOLOCK)              
                  INNER JOIN ClientMaster cm WITH (NOLOCK) ON rm.ClientID = cm.ClientID              
             WHERE rm.RequirementID = @RequirementID              
                   AND cm.CoolingOffPeriod IS NOT NULL;              
             INSERT INTO #TempCandidate              
             (CandidateID,              
              IsCoolingPeriod              
             )              
                    SELECT cm.CandidateID,              
                           0              
                    FROM CandidateMaster cm              
                         INNER JOIN dbo.Split(@Emailto, ';') s ON s.data = cm.Email              
                         INNER JOIN dbo.DelimitedSplit8K(@CandidateIDs, ';') cid ON cid.Item = cm.CandidateID              
    OPTION(MAXRECURSION 0);              
              
             --=========Exclude candidate cooling period of requirement client====================================              
             WITH tmpemp              
                  AS (SELECT s.CandidateID,              
                             enddate.EEDate              
                      FROM Selection S WITH (NOLOCK)              
                           INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = s.SelectionID              
                           INNER JOIN OfferAcceptedTXN otxn WITH (NOLOCK) ON otxn.MultipleSelectionID = ms.MultipleSelectionID              
                           INNER JOIN EmploymentOfferAcceptedTXN eot WITH (NOLOCK) ON eot.OfferAcceptedTXNID = otxn.OfferAcceptedTXNID              
                           INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID              
          INNER JOIN #TempCandidate tc ON tc.CandidateID = s.CandidateID              
                           LEFT OUTER JOIN              
                      (            
                          SELECT EmploymentOATXNID,              
                                 EmploymentExpectedEndDate AS EEDate              
                          FROM EmploymentEnd ED WITH (NOLOCK)              
                          WHERE ModifiedDate =              
                          (              
                              SELECT MAX(ED1.ModifiedDate)              
                              FROM EmploymentEnd ED1 WITH (NOLOCK)              
                              WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID              
                          GROUP BY ED1.EmploymentOATXNID              
                          )              
                      ) enddate ON enddate.EmploymentOATXNID = eot.EmploymentOATXNID              
                      WHERE rm.ClientID = @Clientid)              
                  UPDATE #TempCandidate              
                    SET              
                        EmpEndDate = t1.EEDate,              
                        IsCoolingPeriod = CASE              
                                              WHEN DATEADD(MONTH, ISNULL(@ClientCoolingOffPeriod, 0), t1.EEDate) <= GETDATE()              
                                              THEN 0              
                                              ELSE 1              
                                          END              
                  FROM tmpemp t1              
                  WHERE t1.CandidateID = #TempCandidate.CandidateID;              
             --=====================================================================              
             --=====================================================================              
             --REOMVE FLAG CANDIDATE Archive = 4, Blacklist = 8, Unsubscribe = 11, DNC = 14              
             DELETE FROM #TempCandidate              
             WHERE CandidateID IN              
             (              
                 SELECT CandidateID              
                 FROM vw_FlagCandidateList              
             );              
             --=====================================================================              
             --=====================================================================              
             --Remove candidate is on cooling period on client              
             DELETE FROM #TempCandidate              
             WHERE IsCoolingPeriod = 1;              
             --=================================================              
             ---====insert into assessment               
     DECLARE @CommitedEmail Varchar(MAX) = '';              
             SELECT @min = MIN(rowId),              
                    @max = MAX(rowId)              
             FROM #TempCandidate;              
             WHILE(@min <= @max)              
                 BEGIN              
                     SELECT @CandidateID = CandidateID              
                     FROM #TempCandidate              
                     WHERE rowId = @min;              
      IF EXISTS              
                     (              
                         SELECT CandidateID              
                         FROM CandidateMaster WITH (NOLOCK)               
 WHERE CandidateID = @CandidateID              
                               AND CompanyID=@CompanyID              
                     )              
      BEGIN              
       IF NOT EXISTS              
       (              
        SELECT CandidateID              
        FROM Selection WITH (NOLOCK)              
        WHERE CandidateID = @CandidateID              
           AND RequirementID = @RequirementID              
       )              
        BEGIN              
        BEGIN TRY               
              
         IF EXISTS(Select 1 FROM ResumeMatch RMCh WITH (NOLOCK)              
        WHERE RMCh.RequirementID = @RequirementID              
            AND  RMCh.CandidateID = @CandidateID              
                                                      AND Score > 80)              
            BEGIN              
            SET @PriorityID = 1              
            END              
        ELSE IF EXISTS(Select 1 FROM ResumeMatch RMCh WITH (NOLOCK)            
            WHERE RMCh.RequirementID = @RequirementID              
            AND  RMCh.CandidateID = @CandidateID              
                                                      AND Score between 60 and 80)              
            BEGIN              
            SET @PriorityID = 2              
            END              
        ELSE IF EXISTS(Select 1 FROM ResumeMatch RMCh WITH (NOLOCK)              
            WHERE RMCh.RequirementID = @RequirementID              
            AND  RMCh.CandidateID = @CandidateID              
                                                      AND Score between 50 and 60)              
            BEGIN              
            SET @PriorityID = 3              
   END              
              
         BEGIN TRANSACTION;              
         DECLARE @SelectionID INT;              
         INSERT INTO Selection              
         (CandidateID,              
          PriorityID,              
          RequirementID,              
          SelectionDate,              
          CompanyID              
         )              
         VALUES              
         (@CandidateID,              
          @PriorityID,              
          @RequirementID,              
          GETDATE(),              
          @CompanyID              
         );              
                          
         --SingleSelection               
         SELECT @SelectionID = SCOPE_IDENTITY();              
         INSERT INTO SingleSelection              
         (SelectionID,              
          ActionID,              
          CompanyID              
         )              
         VALUES              
         (@SelectionID,              
          1,              
          @CompanyID              
         );                    
                          
         --MultipleSelection               
         INSERT INTO MultipleSelection              
         (ActionTaken,              
          ActionTakenDate,              
          UserID,              
          SelectionID,              
          CompanyID              
         )              
         VALUES              
         (1,              
          GETDATE(),              
          @UserID,              
          @SelectionID,              
          @CompanyID              
         );              
         EXEC [dbo].[Beta_Usp_IU_SelectionUserLogTxn]              
           @SelectionID,              
           @UserID,              
           1,              
           NULL,              
           @CompanyID;              
              
         COMMIT TRANSACTION;              
              
          IF @@TRANCOUNT = 0               
            BEGIN              
             SET @CommitedEmail = @CommitedEmail +';'+(Select C1M.Email from CandidateMaster C1M WITH(NOLOCK) Where C1M.CandidateID = @CandidateID)                 
            END              
                       
        END TRY              
        BEGIN CATCH               
            IF @@TRANCOUNT > 0               
            BEGIN              
            ROLLBACK TRANSACTION              
            END              
         EXEC dbo.uspErrorHandling;              
        END CATCH               
  END;     
  ELSE     
  BEGIN     
   SET @CommitedEmail = @CommitedEmail +';'+(Select C1M.Email from CandidateMaster C1M WITH(NOLOCK) Where C1M.CandidateID = @CandidateID)  -- fix for mail not sending              
  END    
      END              
                SET @CandidateID = 0;              
                     SET @min = @min + 1;              
                 END;              
             --====================================================================              
    -- IF @CommitedEmail <> '' AND @CommitedEmail IS NOT NULL              
    --BEGIN              
    SET @EmailTo = @CommitedEmail              
    --END              
              
  IF(@EmailTo IS NOT NULL AND @EmailTo <> '')      
  BEGIN      
             INSERT INTO [dbo].[EmailToCandidate]              
             ([FromEmailID],              
              [EmailTo],              
              [EmailSubject],              
              [EmailBody],              
              [EmailSentDate],              
              [EmailSentTypeID],              
              [RequirementID],              
              [UserID],              
              CompanyID              
             )              
             VALUES              
             (@FromEmailID,              
              @EmailTo,              
              @EmailSubject,              
              @EmailBody,              
              GETDATE(),              
              @EmailSentTypeID,              
              @RequirementID,              
              @UserID,              
              @CompanyID              
             );              
             SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');              
              
          
        ----=========== Insert Email Templated tracking data ------------------                
      DECLARE @EID int  = null;            
   DECLARE @RecentETCTemplateTxnID INT;            
   DECLARE @MarketingNote NVARCHAR(MAX);            
      Select @EID = ViewID from RequirementMarketingNote WITH(NOLOCK) WHERE RequirementId  = @RequirementID;                
      if @EID > 0                 
      BEGIN                
       INSERT INTO EmailToCandidateTemplateTxn (                
             EmailToCandidateID                
             ,TemplateTableTypeID                
             ,TemplateTableTypeMasterID                
       ,CompanyID)                
       Values(@EmailToCandidateID, 2, @EID, @CompanyID);            
                
      SET @RecentETCTemplateTxnID = IDENT_CURRENT('EmailToCandidateTemplateTxn');             
      END                
            
 -- Update RequirementMarketingNote, replacing the placeholder #ETCTemplateTxnID#            
  IF @RecentETCTemplateTxnID IS NOT NULL OR @RecentETCTemplateTxnID <> 0            
  BEGIN            
      -- Fetch the existing Marketing Note            
      SELECT top 1 @MarketingNote = EmailBody            
      FROM EmailToCandidate            
      WHERE EmailToCandidateID = @EmailToCandidateID;            
              
      -- Replace #ETCTemplateTxnID# with the actual ID            
      SET @MarketingNote = REPLACE(@MarketingNote, '#ETCTemplateTxnID#', LTRIM(STR(@RecentETCTemplateTxnID)));            
      SET @MarketingNote = REPLACE(@MarketingNote, '%23ETCTemplateTxnID%23', LTRIM(STR(@RecentETCTemplateTxnID)));            
      -- Update the RequirementMarketingNote with the updated note            
      UPDATE EmailToCandidate            
      SET EmailBody = @MarketingNote            
      WHERE EmailToCandidateID = @EmailToCandidateID;            
  END            
          
          
   ----- Notification sent to mobile user (Candidate)              
   DECLARE @Time Datetime = getdate();              
               
   INSERT INTO [dbo].RTNCloudNotification              
     (IsSend,              
     ActionID,              
     CandidateID,              
     RequirementID,              
     NotificationRequestDateTime,              
     NotificationID              
     )              
                     
    Select 0              
     ,16              
     ,T.CandidateID              
     ,@RequirementID              
     ,@Time              
     ,19              
     FROM #TempCandidate T              
     INNER JOIN [dbo].[CandidateTokenTxn] CTT WITH(NOLOCK) ON T.CandidateID = CTT.CandidateID              
     WHERE IsActive = 1              
              
              
      
   IF(@EmailToCandidateID <> 0              
                OR @EmailToCandidateID IS NOT NULL)              
                 BEGIN              
                     INSERT INTO EmailToCandidateTxn              
                     (EmailToCandidateID,              
                      CompanyID,              
                      CandidateID              
                     )              
                            SELECT @EmailToCandidateID,              
                                   @CompanyID,              
                                   T.CandidateID              
    FROM #TempCandidate T              
        INNER JOIN CandidateMaster CM1 WITH(NOLOCK) ON T.CandidateID = CM1.CandidateID              
        --INNER JOIN(SELECT DATA FROM DBO.Split(@CommitedEmail, ';'))X ON X.Data = CM1.Email;              
                     EXEC Beta_usp_IU_Replica_EmailToCandidate              
                          @EmailToCandidateID;           
              
      -----====================================================================             
                 END;        
           
      END;      
             DROP TABLE #TempCandidate;              
         END TRY              
         BEGIN CATCH              
    IF @@TRANCOUNT > 0               
    BEGIN              
    ROLLBACK TRANSACTION              
    END              
             EXEC dbo.uspErrorHandling;              
         END CATCH;              
     END;

GO

