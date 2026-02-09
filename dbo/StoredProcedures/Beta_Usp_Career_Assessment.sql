
CREATE PROCEDURE [Beta_Usp_Career_Assessment] 

/*
Author		: Vaibhavi Raval
Updated On	: 13/03/2019
Description : Requirement Wise Candidate Assessment Details... 
Parameters	: Exec [Beta_Usp_Career_Assessment] '', '', 0,1
*/

(@RequirementIDs VARCHAR(MAX) = NULL,
 @CandidateIDs   VARCHAR(MAX) = NULL,
 @UserID         INT          = 0,
 @AccountType    INT          = 1,
 @PriorityID     INT          = 0)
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


             /* Create Temp Table for Requirement IDs. */

             DECLARE @tblRequirement TABLE
             (rowId         INT,
              RequirementID INT
             );
             INSERT INTO @tblRequirement
                    SELECT *
                    FROM DelimitedSplit8K(@RequirementIDs, ',')
                    WHERE Item <> 0;

             /* Create Temp Table for Candidate IDs. */

             DECLARE @tblCandidate TABLE
             (rowId       INT,
              CandidateID INT
             );
             INSERT INTO @tblCandidate
                    SELECT *
                    FROM DelimitedSplit8K(@CandidateIDs, ',')
                    WHERE Item <> 0; 

             --DELETE UNSUBSCRIBE AND BLACKLISTED CANDIDATE 

             DELETE FROM @tblCandidate
             WHERE CandidateID IN
             (
                 SELECT CandidateID
                 FROM vw_FlagCandidateList
             );


             /* SET  Value of Records of Temp Table for Requirement IDs. */

             SELECT @minReq = 1,
                    @maxReq = COUNT(rowid)
             FROM @tblRequirement;


             /* SET  Value of Records of Temp Table for Candidate IDs. */

             SELECT @minCan = 1,
                    @maxCan = COUNT(rowid)
             FROM @tblCandidate;
             WHILE(@minReq <= @maxReq)
                 BEGIN
                     SELECT @RequirementID = RequirementID
                     FROM @tblRequirement
                     WHERE rowId = @minReq;
		
                     /* Get Requirement's client and its cooling period. */

                     SELECT @ClientCoolingOffPeriod = cm.CoolingOffPeriod,
                            @Clientid = cm.ClientID
                     FROM RequirementMaster rm WITH (NOLOCK)
                          INNER JOIN ClientMaster cm WITH (NOLOCK) ON rm.ClientID = cm.ClientID
                     WHERE rm.RequirementID = @RequirementID
                           AND cm.CoolingOffPeriod IS NOT NULL;
								
                     /* Get Candidate and insert inselection */

                     WHILE(@maxCan >= @minCan)
                         BEGIN
                             SELECT @CandidateID = CandidateID
                             FROM @tblCandidate
                             WHERE rowId = @maxCan;
                             IF(@CandidateID <> 0)
                                 BEGIN
							
                                     /* get candidate not rehireable. */

                                     IF(NOT EXISTS
                                       (
                                           SELECT 1
                                           FROM CandidateNotRehireableTxn t WITH (NOLOCK)
                                                INNER JOIN RequirementMaster r WITH (NOLOCK) ON t.ClientID = r.ClientID
                                                INNER JOIN CandidateNotRehireable c WITH (NOLOCK) ON c.CandidateNotRehireableID = t.CandidateNotRehireableID
                                           WHERE RequirementID = @RequirementID
                                                 AND CandidateID = @CandidateID
                                       ))
                                         BEGIN
				
                                             /* get enddate for candidate for given requirment's client. */

                                             SELECT @EndDate = MAX(ee.EmploymentExpectedEndDate)
                                             FROM EmploymentEnd ee WITH (NOLOCK)
                                                  INNER JOIN EmploymentOfferAcceptedTXN eot WITH (NOLOCK) ON ee.EmploymentOATXNID = eot.EmploymentOATXNID
                                                  INNER JOIN OfferAcceptedTXN otxn WITH (NOLOCK) ON otxn.OfferAcceptedTXNID = eot.OfferAcceptedTXNID
                                                  INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.MultipleSelectionID = otxn.MultipleSelectionID
                                                  INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
                                                  INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
                                             WHERE CandidateID = @CandidateID
                                                   AND rm.ClientID = @Clientid
                                             GROUP BY EE.EmploymentOATXNID,
                                                      EE.ModifiedDate;
								
                                             /*  check cooling period,enddate for client */

                                             IF(@EndDate IS NULL
                                                OR DATEADD(month, ISNULL(@ClientCoolingOffPeriod, 0), @EndDate) <= GETDATE())
                                                 BEGIN
                                                     IF(NOT EXISTS
                                                       (
                                                           SELECT 1
                                                           FROM Selection WITH (NOLOCK)
                                                           WHERE RequirementID = @RequirementID
                                                                 AND CandidateID = @CandidateID
                                                       ))
                                                         BEGIN
                                                             BEGIN TRANSACTION;
                                                             --Selection	
                                                             INSERT INTO Selection
                                                             (CandidateID,
                                                              PriorityID,
                                                              RequirementID,
                                                              SelectionDate
                                                             )
                                                             VALUES
                                                             (@CandidateID,
                                                              @PriorityID,
                                                              @RequirementID,
                                                              GETDATE()
                                                             );
												
                                                             --SingleSelection	
                                                             SELECT @SelectionID = SCOPE_IDENTITY();
                                                             INSERT INTO SingleSelection
                                                             (SelectionID,
                                                              ActionID
                                                             )
                                                             VALUES
                                                             (@SelectionID,
                                                              1
                                                             );						
												
                                                             --MultipleSelection	
                                                             INSERT INTO MultipleSelection
                                                             (ActionTaken,
                                                              ActionTakenDate,
                                                              UserID,
                                                              SelectionID
                                                             )
                                                             VALUES
                                                             (1,
                                                              GETDATE(),
                                                              @UserID,
                                                              @SelectionID
                                                             );
                                                             EXEC [dbo].[Usp_IU_SelectionUserLogTxn]
                                                                  @SelectionID,
                                                                  @UserID,
                                                                  1;
                                                             COMMIT TRANSACTION;
                                                         END;
                                                 END;
                                         END;
                                 END;
                             SET @CandidateID = 0;
                             SET @maxCan = @maxCan - 1;
                         END;
                     SET @minReq = @minReq + 1;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

