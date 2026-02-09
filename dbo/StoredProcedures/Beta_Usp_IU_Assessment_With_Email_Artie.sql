CREATE PROCEDURE [dbo].[Beta_Usp_IU_Assessment_With_Email_Artie]    
-- =============================================    
-- Author  : Sandip Patel.    
-- Create date : 02-09-2021    
-- Description : Insert EmailToCandidate FROM ASSESMENT     
-- Parameters : Exec [Beta_Usp_IU_Assessment_With_Email_Artie] 0,'sandippatel@rangam.com','test','test',1,12452,11254,23    
-- =============================================    
-- Changed History  
-- Srno  Updated Date  Updated By   Purpose to changed  
-- 1  25-10-2023   Sandip Patel  Add Candidate Skill list and Resolved the Error - "Cannot insert the value NULL into column 'UserID', table 'TalentArbor.Dbo.EmailToCandidate'; column does not allow nulls. INSERT fails."  
-- 2  12-Dec-2023   Sandip Patel.  Add Logic for Display 'Rangam Jobs' when email sent by userid 1560 and marketing email type.  
--3         05 MAY 2025      Sunil Jadhav       Replaced the Schedule a call link as per TalentArbor functionality    
--4         21 Aug 202       Sunil Jadhav       Added Code to log the processs to get root cause of the issue   
-- Add the parameters for the stored procedure here      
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
              IsCoolingPeriod BIT,    
     EmailTo  VARCHAR(100)    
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
              IsCoolingPeriod, EmailTo    
             )    
                    SELECT cm.CandidateID,    
                           0, CM.Email    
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
    
             --SELECT * FROM #TempCandidate;    
         
             ---====insert into assessment     
     DECLARE @CommitedEmail Varchar(1000) = '';    
             SELECT @min = 1,--MIN(rowId),    
                    @max = MAX(rowId)    
             FROM #TempCandidate;    
    
             WHILE(@min <= @max)    
                 BEGIN    
     DECLARE @CandidateFName Varchar(50)  = '', @CandidateEmailTo Varchar(100)  = '', @CandEmailBody NVarchar(max) =  @EmailBody, @SelectionID INT=0;    
    
    SET @EmailToCandidateID = 0;    
                     SELECT @CandidateID = CM.CandidateID, @CandidateEmailTo = EmailTo, @CandidateFName = CM.FirstName    
                     FROM #TempCandidate T INNER JOIN CandidateMaster CM WITH (NOLOCK)  ON T.CandidateID = CM.CandidateID    
                     WHERE rowId = @min;    
    
    
    
    IF EXISTS    
                     (    
                         SELECT CandidateID    
                         FROM CandidateMaster WITH (NOLOCK)     
                         WHERE CandidateID = @CandidateID    
                     )    
      BEGIN    
    
       DECLARE @Skills varchar(250) = ''  
         
        
      ;WITH SSS as (  
      Select DISTINCT SS.Skills from SkillAddedTxn SAT WITH(NOLOCK)  
      INNER JOIN SkillSource SS  WITH(NOLOCK) ON SAT.SkillSourceID = SS.SkillSourceID  
      Where SAT.RequirementId = @RequirementID  
      )  
      Select @Skills = (Select  Skills as 'li' from SSS  
        for xml path('ul'))  
                                   
    
      Select @CandEmailBody = REPLACE(@CandEmailBody, '#KeySummary#', ISNULL(@Skills,''))  
    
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
    
         --BEGIN TRANSACTION;    
    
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
    
             -------------  Stop Email when assessment done by Artie 2.0 --- Commented by sandip patel on 27 Feb 2024  
            BEGIN    
    IF NOT EXISTS(Select 1 from RequirementMaster RMM WITH(NOLOCK) WHERE RMM.ClientID in (355) and RMM.RequirementID = @RequirementID  
     AND  RequirementID in (120842,120839,120838,120837,120833,120832,120831,120829,120828,120827,120826,120824,120823,120822,120821,120820,120819))  
    BEGIN  
               
    --SET @CommitedEmail = @CommitedEmail +';'+(Select C1M.Email from CandidateMaster C1M WITH(NOLOCK) Where C1M.CandidateID = @CandidateID)       
    
    SET @CandEmailBody = REPLACE(REPLACE(@CandEmailBody,'#Schedule#','https://sourcepros.com/righttorepresent/CandidateCallRequest/create?selid=' + [dbo].AESEncrypt(CAST(@SelectionID as varchar(20)) ) ), '#CandidateFirstName#',ISNULL(@CandidateFName,'') )
    
    
    
   
    
     ------IF EXISTS(Select 1 from [dbo].[RequirementMaster] req WITH(NOLOCK) WHERE IsRemoteLocation = 0 and Req.RequirementID = @RequirementID)  
   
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
       @CandidateEmailTo,    
       @EmailSubject,    
       @CandEmailBody,    
       GETDATE(),    
       2, ----------@EmailSentTypeID,    
       @RequirementID,    
       1560,  ------ISNULL(@UserID,1560),    
       @CompanyID    
      );    
    
      SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');    
    
      IF(@EmailToCandidateID > 0    
      AND @EmailToCandidateID IS NOT NULL)    
      BEGIN    
       INSERT INTO EmailToCandidateTxn    
       (EmailToCandidateID,    
        CompanyID,    
        CandidateID    
       )    
       SELECT @EmailToCandidateID,    
         @CompanyID,    
         @CandidateID    
    
       EXEC Beta_usp_IU_Replica_EmailToCandidate    
        @EmailToCandidateID;    
      END                 
      END  
  
    END  
   END  
        --COMMIT TRANSACTION;    
        END TRY    
        BEGIN CATCH     
            --IF @@TRANCOUNT > 0     
            --BEGIN    
            --ROLLBACK TRANSACTION    
            --END    
         EXEC dbo.uspErrorHandling;    
        END CATCH     
        END;    
      END    
                     SET @CandidateID = 0;    
                     SET @CandidateFName = '';    
                     SET @min = @min + 1;    
                 END;    
             --====================================================================    
    -- IF @CommitedEmail <> '' AND @CommitedEmail IS NOT NULL    
    --BEGIN    
    --SET @EmailTo = @CommitedEmail    
    --END    
     
    
             DROP TABLE #TempCandidate;    
         END TRY    
         BEGIN CATCH    
    --IF @@TRANCOUNT > 0     
    --BEGIN    
    --ROLLBACK TRANSACTION    
    --END    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
     END;

GO

