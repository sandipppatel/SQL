
CREATE PROCEDURE [usp_RTN_CandidateApplyOnJob] 

/*
Author		: Sandip Patel.
Updated On	: 11/12/2017
Description	: Set Candidate Applied Requirement Wise Candidate Assessment Details... 
Parameters	: Exec [usp_RTN_CandidateApplyOnJob] '', '', 0,1

*/
--DECLARE 
@RequirementIDs VARCHAR(MAX) = NULL,
@CandidateIDs   VARCHAR(MAX) = NULL,
@UserID         INT          = 0,
@AccountType    INT          = 1,
@PriorityID     INT          = 1
AS
     BEGIN
         BEGIN TRY--added by kunal
		 BEGIN TRANSACTION A
             SET NOCOUNT ON;
             SET @UserID =
             (
                 SELECT TOP 1 UserID
                 FROM UserMaster
                 WHERE DisplayUserName = 'RTN'
             );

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
                                                OR DATEADD(month, isNull(@ClientCoolingOffPeriod, 0), @EndDate) <= GETDATE())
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


												      ----------------------- ---------------------------
													 ---- Notification of Candidate Apply Through RTN   
													 ----------------------- ---------------------------
													 EXEC [dbo].[Usp_RTN_IU_CloudNotificationForCandidateStatus]
													   @SelectionID
													   ,1


												   -------------------Email send to Candidate, when he is registering from RTN.
												    DECLARE @EmailTo varchar(150) = (Select top 1 Email from CandidateMaster Where CandidateID = @CandidateID)
													   EXEC [dbo].[Usp_RTN_SendMail] @EmailTo = @EmailTo, @EmailTemplateID = 61, @RequirementID = @RequirementID, @CandidateID= @CandidateID
										  
												    ------------------Email send to Rangam, when Candidate is registering from RTN.
												    DECLARE @ToEmailList varchar(250) = 'sandippatel@rangam.com'
												     --(SELECT TOP 1 UM.UserEmail from  RequirementUserTxn RUT WITH (NOLOCK) 
																	--			    INNER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID	
																	--			WHERE RUT.RequirementID = @RequirementId)
												    IF @ToEmailList <> '' and @ToEmailList IS NOT NULL
												    BEGIN
													   EXEC [dbo].[Usp_RTN_SendMail] @EmailTo = @ToEmailList, @EmailTemplateID = 64, @RequirementID = @RequirementID, @CandidateID= @CandidateID
												    END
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
             --IF @@TRANCOUNT = 0 
             --  BEGIN
             --		SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 209)
             --  END
		COMMIT TRANSACTION A
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
			 IF @@TRANCOUNT>0
             ROLLBACK TRANSACTION A;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 208);
         END CATCH;
     END;

GO

