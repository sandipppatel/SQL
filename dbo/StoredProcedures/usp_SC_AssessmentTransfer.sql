
  
CREATE PROCEDURE [usp_SC_AssessmentTransfer] 
/*  
Author  : Ravisha  
Updated On : 02 Jan 2025  
Description : Requirement Wise Candidate Assessment Details...   
Parameters : Exec [usp_SC_AssessmentTransfer] '3974,','12631', 42,32,4,32  
*/  
(  
 @RequirementIDs     VARCHAR(MAX) = '',  
 @CandidateIDs       VARCHAR(MAX) = '',  
 @UserID             INT          = 0,  
 @AccountType        INT          = 1,  
 @PriorityID         INT          = 0,  
 @Flag        INT    = 0,  
 @AppliedByCandidate INT    = 0 -- Added by Vaibhavi on 29 Sept 2021 - CAB 5345  
)  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @minReq INT;  
             DECLARE @maxReq INT;  
             DECLARE @minCan INT;  
             DECLARE @maxCan INT;  
             DECLARE @RequirementID INT;  
             DECLARE @CandidateID INT= 0;  
             DECLARE @SelectionID INT;  
             DECLARE @ClientCoolingOffPeriod INT;  
             DECLARE @EndDate DATETIME;  
             DECLARE @Clientid INT;  
             DECLARE @ActionID INT, @RoleID INT, @CompanyID INT;  
             SET @RoleID =  
             (  
                 SELECT RoleID  
                 FROM UserMaster WITH (NOLOCK)  
                 WHERE UserID = @UserID  
             );  
             --IF @RoleID = 3 // change by vaibhavi - allowed tl and tr of service provider to assign candidate to submission only  
             --   AND  
    SET @ActionID = 2; 
			
			/* Create Temp Table for Requirement IDs. */  
  
             DECLARE @tblRequirement TABLE  
             (rowId         INT,  
              RequirementID INT,
			  CompanyID INT
             );  
             INSERT INTO @tblRequirement  
                    SELECT * ,0 
                    FROM dbo.split(@RequirementIDs, ',')  
                    WHERE data <> 0;  
			 
			 UPDATE T
				SET T.CompanyID = R.CompanyID
				FROM @tblRequirement T
				JOIN RequirementMaster R
				ON T.RequirementID = R.RequirementID;

             /* Create Temp Table for Candidate IDs. */  
  
             DECLARE @tblCandidate TABLE  
             (rowId       INT,  
              CandidateID INT  
             );  
             INSERT INTO @tblCandidate  
                    SELECT *  
                    FROM dbo.split(@CandidateIDs, ',')  
                    WHERE data <> 0;  
  
             --DELETE UNSUBSCRIBE AND BLACKLISTED CANDIDATE   
  
             DELETE FROM @tblCandidate  
             WHERE CandidateID IN  
             (  
                 SELECT CandidateID  
                 FROM vw_FlagCandidateList  
             );  
  
             /* SET  Value of Records of Temp Table for Requirement IDs. */  
  
             SELECT @minReq = 1, @maxReq = COUNT(rowid)  
             FROM @tblRequirement;  
  
             WHILE(@minReq <= @maxReq)  
                 BEGIN  
                     SELECT @RequirementID = RequirementID  , @CompanyID = CompanyID
                     FROM @tblRequirement  
                     WHERE rowId = @minReq;    
     
                     /* Get Candidate and insert inselection */  
         SET @minCan = 1;   
         SET @maxCan = (SELECT COUNT(rowid) FROM @tblCandidate);  
  
                     WHILE(@minCan <= @maxCan)  
                         BEGIN  
                             SELECT @CandidateID = CandidateID  
                             FROM @tblCandidate  
                             WHERE rowId = @minCan;  
                             IF(@CandidateID <> 0)  
                                 BEGIN  
                                     IF(NOT EXISTS  
                                       (  
                                           SELECT 1  
           FROM Selection WITH (NOLOCK)  
                                           WHERE RequirementID = @RequirementID  
                                          
       AND CandidateID = @CandidateID  
                                       ))  
                                         BEGIN  
                                             --BEGIN TRANSACTION;  
                                             --Selection   
                                             INSERT INTO Selection  
                                             (CandidateID,  
                                              RequirementID,  
                                              SelectionDate,  
                                              CompanyID,  
                                              PriorityID  
                                             ) --Added CompanyID by Drashti on 31st May 2017  
                                             VALUES  
                                             (@CandidateID,  
                                              @RequirementID,  
                                              GETDATE(),  
                                              @CompanyID,  
                                              1  
                                             );    --Added CompanyID by Drashti on 31st May 2017  
                                             --SingleSelection   
                                             SELECT @SelectionID = SCOPE_IDENTITY();  
                                             INSERT INTO SingleSelection  
                                             (SelectionID,  
                                              ActionID,  
                                              CompanyID  
                                             ) --Added CompanyID by Drashti on 31st May 2017  
                                             VALUES  
                                             (@SelectionID,  
                                              @ActionID,  
                                              @CompanyID --Added CompanyID by Drashti on 31st May 2017   
                                             );          
                                             --MultipleSelection   
                                             INSERT INTO MultipleSelection  
                                             (ActionTaken,  
                                              ActionTakenDate,  
                                              UserID,  
                                              SelectionID,  
                                              CompanyID --Added CompanyID by Drashti on 31st May 2017                            
                                             )   
                                             VALUES  
                                             (@ActionID,  
                                              GETDATE(),  
                                              @UserID,  
                                              @SelectionID,  
                                              @CompanyID--Added CompanyID by Drashti on 31st May 2017                
                                             );                           
  
                                             DECLARE @MultipleSelectionID INT= 0, @ID INT= 0;  
                                             SELECT @MultipleSelectionID = SCOPE_IDENTITY();  
  
            -- IF Candidate applies himself, make entry in this table - CAB 7469  
            IF @AppliedByCandidate = 1 -- Added by Vaibhavi on 29 Sept 2021         
            BEGIN  
            IF NOT EXISTS  
            (  
             SELECT 1  
             FROM CandidateSelfApplied WITH (NOLOCK)  
             WHERE MultipleSelectionID = @MultipleSelectionID  
            )  
            BEGIN  
             INSERT INTO CandidateSelfApplied  
             (  
              MultipleSelectionID,  
              AppliedByCandidate  
             )  
             VALUES  
             (  
              @MultipleSelectionID,  
              1  
     
        )  
            END  
            -- End CAB 7469  
            END  
                                             IF NOT EXISTS  
                                             (  
                                                 SELECT 1  
                                                 FROM ProspectiveTXN WITH (NOLOCK)  
                                                 WHERE MultipleSelectionID = @MultipleSelectionID  
                                             ) AND @ActionID = 2  
                                                 BEGIN  
                                                     INSERT INTO [dbo].[ProspectiveMaster]  
                                                     (ContractTypeID,  
                                                      ProspectiveDistanceInMiles,  
                                                      Amount,  
                                                      PayRateID,  
                                                      [Availability],  
                                                      Comments,  
                                                      CompanyID --Added by Drashti on 31st may 2017  
                                                     )  
                                                     VALUES  
                                                     (ISNULL(  
                                                            (  
                                                                SELECT TOP 1 ContractTypeID  
                                                                FROM RequirementContractTypeTxn WITH (NOLOCK)  
                                                                WHERE RequirementID = @RequirementID  
                                                                ORDER BY RequirementContractTypeTxnId DESC  
                                                            ), NULL),  
                                                      10.0,  
                                                      ISNULL(  
                                                            (  
                                                                SELECT PayRateToCandidate  
                                                                FROM RequirementRate WITH (NOLOCK)  
                                                                WHERE RequirementID = @RequirementID  
                                                            ), 0),  
                                                      ISNULL(  
                                                            (  
                                                                SELECT PayRateTypeID  
                                                                FROM RequirementRate WITH (NOLOCK)  
                                                                WHERE RequirementID = @RequirementID  
                                                            ), NULL),  
                                                      NULL,  
                                                      CASE WHEN @Flag > 0 THEN 'This candidate has been transferred' ELSE NULL END,  
                                                      @CompanyID--Added by Drashti on 31st may 2017  
                                                     );  
                                                     SET @ID = IDENT_CURRENT('ProspectiveMaster');  
                                                     IF(@ID <> 0)  
                                                         BEGIN  
                                                             INSERT INTO [dbo].ProspectiveTXN  
                                                             (MultipleSelectionID,  
                                                              ProspectiveID,  
                                                              CompanyID--Added by Drashti on 31st may 2017  
                             
                                )  
               VALUES  
          (@MultipleSelectionID,  
                                                              @ID,  
                                                              @CompanyID--Added by Drashti on 31st may 2017  
                                                             );  
                                                         END;  
                                                 END;                                               
                                             --IF(@ID <> 0)  
                                             --    BEGIN  
                                             --        IF(NOT EXISTS  
                                             --          (  
                                             --              SELECT 1  
                                             --              FROM [dbo].ProspectiveVendor WITH (NOLOCK)  
                                             --              WHERE ProspectiveID = 0  
                                             --          ))  
                                             --            BEGIN  
                                             --                IF(@VendorID <> 0)  
                                             --                    BEGIN  
                                             --                        INSERT INTO [dbo].ProspectiveVendor  
                                             --                        (ProspectiveID,  
                                             --                         VendorID,  
                                             --                         CompanyID --Added by Drashti on 31st may 2017  
                                             --                        )  
                                             --                        VALUES  
                                             --                        (@ID,  
                                             --                         @VendorID,  
                                             --                         @CompanyID --Added by Drashti on 31st may 2017  
                                             --                        );  
                                             --                    END;  
                                             --            END;                                                      
                                             --    END;  
         --@RoleID = 3  
         --                                       AND  
                                             IF  @ActionID = 3 ----------@CompanyID <> 1 AND @CompanyID <> 0  
                                                 BEGIN  
                                                     INSERT INTO SubmissionMaster  
                                                     (BillRateFromClient,  
                                                      PayRateToCandidate,  
                                                      PayRateTypeID,  
                                                      SubmissionStatus,  
                                                      IsReadyForBackgroundCheck,  
                                                      IsReadyForDrugTest,  
                                                      CompanyID  
                                                     )  
                                                            SELECT ISNULL(BillRateFromClient, 0),  
                                                                   ISNULL(PayRateToCandidate, 0),  
                                                                   ISNULL(PayRateTypeID, 1),  
                                                                   1,  
                                                                   1,  
                                                                   1,  
                                               
                    @CompanyID  
                                    FROM RequirementRate WITH(NOLOCK)  
                               WHERE RequirementID = @RequirementID;  
  
                                                     DECLARE @SubmissionID INT= 0;  
                                                     SELECT @SubmissionID = SCOPE_IDENTITY();  
  
                                                     INSERT INTO SubmissionTXN  
             (MultipleSelectionID,  
              SubmissionID  
             )  
                                                            SELECT @MultipleSelectionID,  
                                                                   @SubmissionID;  
                                                 END;  
                                             --COMMIT TRANSACTION;  
                                         END;  
                                 END;  
                             SET @CandidateID = 0;  
                             SET @minCan = @minCan + 1;  
                         END;  
                     SET @minReq = @minReq + 1;  
                 END;  
  
     
             --FOR SEND EMAIL TO WHEN SERVICE PROVIDER SUBMIT THE CANDIDATE ON REQUIREMNT  
             SELECT RM.RequirementID,  
                    RequirementCode,  
                    jtm.JobTitleText,  
                    ISNULL(RUT.AccountManager, 0) AS AccountManagerID,  
                    ISNULL(RUT.TeamLead, 0) AS TeamLeadID,  
                    CAND.FirstName,  
                    CAND.LastName,  
                    CAND.Email,  
                    CAND.Mobile,  
                    cand.CandidateID,  
    ss.SelectionID  
             INTO #tbl  
             FROM RequirementMaster AS RM WITH (NOLOCK)  
                  INNER JOIN CategoryMaster AS CM WITH (NOLOCK) ON CM.CategoryID = RM.CategoryID  
                  INNER JOIN RequirementRate AS RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID  
                  INNER JOIN RequirementDates AS RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID  
                  LEFT JOIN RequirementUserTxn AS RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                  INNER JOIN JobTitleMaster AS JTM WITH (NOLOCK) ON jtm.jobtitleId = RM.jobtitleID  
                  LEFT JOIN RequirementLocation AS RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
                  LEFT JOIN vw_AddressDetail AS AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID  
                  INNER JOIN @tblRequirement TBLR ON TBLR.RequirementID = RM.RequirementID  
                  INNER JOIN Selection ss WITH (NOLOCK) ON SS.RequirementID = TBLR.RequirementID  
                  LEFT OUTER JOIN RequirementUserTxn RU WITH (NOLOCK) ON RU.RequirementID = RM.RequirementID  
                  INNER JOIN @tblCandidate TBLC ON TBLC.CandidateID = SS.CandidateID  
                  INNER JOIN CandidateMaster CAND WITH (NOLOCK) ON CAND.CandidateID = TBLC.CandidateID;  
             SELECT *  
             FROM #tbl  
             WHERE AccountManagerID <> 0  
                   OR TeamLeadID <> 0;  
             SELECT DISTINCT  
                    AccountManagerID,  
                    TeamLeadID  
             INTO #tblEmail  
             FROM #tbl  
             WHERE AccountManagerID <> 0  
                   OR TeamLeadID <> 0;  
             SELECT DISTINCT  
                    ut.*,  
             (  
                 SELECT um.UserEmail  
                 FROM UserMaster UM WITH (NOLOCK) --inner join UserCompanyTxn UCT WITH(NOLOCK)  
                      -- on uct.CompanyID=1 and um.UserID=UCT.UserID  
                      INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON fm.UserID = um.UserID  
                                                                     AND fm.IsActive = 1  
                 WHERE UM.UserID = ut.TeamLeadID  
             ) AS TLEmail,  
      
       (  
                 SELECT um.UserEmail  
                 FROM UserMaster UM WITH (NOLOCK) --inner join UserCompanyTxn UCT WITH(NOLOCK)  
        -- on uct.CompanyID=1 and um.UserID=UCT.UserID  
                      INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON fm.UserID = um.UserID  
                                                                     AND fm.IsActive = 1  
                 WHERE UM.UserID = ut.AccountManagerID  
             ) AS AMEmail  
             FROM #tblEmail ut;  
             DROP TABLE #tbl;  
             DROP TABLE #tblEmail;  
  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
             --ROLLBACK TRAN;  
         END CATCH;  
     END;

GO

