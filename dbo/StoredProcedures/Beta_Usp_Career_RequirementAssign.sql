
CREATE PROCEDURE [Beta_Usp_Career_RequirementAssign] 
/*
			
			  Author:	Nehal and Haresh		
		Created date:	28th Aug 2015
		 Description:	Procedure is useful for 
						Assigning Candidate or Requirement, viceversa
						from Candidate Matches and Requirement Matches, respectively.
		  Parameters:	FYI - 159 - AstraZeneca client
							  444 - USER ID or Login ID
						Exec Beta_Usp_Career_RequirementAssign 159
						Exec Beta_Usp_Career_RequirementAssign 159,NULL,NULL,1 -- For All Open
						Exec Beta_Usp_Career_RequirementAssign 159,NULL,1,NULL -- For All Assign
						Exec Beta_Usp_Career_RequirementAssign 0,316,0,0 -- For User Assign
						Exec Beta_Usp_Career_RequirementAssign 0,316,0,1 -- For User Assign
						Exec Beta_Usp_Career_RequirementAssign 159,316,NULL,NULL -- For My Assign ID.
						Exec Beta_Usp_Career_RequirementAssign 0,0,0,0,13842,1  
						Exec Beta_Usp_Career_RequirementAssign 105,313,0,0,0,1  
						Exec Beta_Usp_Career_RequirementAssign 105,316,0,01,0,0  
						Exec Beta_Usp_Career_RequirementAssign 3,0,0,01,0,0,0 
						*/
@ClientID             INT = 0,
@MyAssignID           INT = 0,
@AllAssign            BIT = 0,
@AllOpen              BIT = 0,
@CandidateID          INT = 0,
@ClientAccountTypeID  INT = 1,
@PipelinedRequirement BIT = 0
AS
     BEGIN
         BEGIN TRY
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
             SET NOCOUNT ON;
             DECLARE @cmd VARCHAR(MAX), @dropTempTable VARCHAR(1000);
             DECLARE @whereClause NVARCHAR(MAX);
             SET @whereClause = NULL;
             IF(@PipelinedRequirement = 0
                OR @PipelinedRequirement IS NULL)
                 BEGIN
                     SELECT RM.RequirementID,
                            RM.RequirementCode,
                            cm.CityName,
                            sm.StateShortName AS StateName,
                            zcm.ZIPCode,
                            jt.JobTitleText
                     FROM REQUIREMENTMASTER RM WITH (NOLOCK)
                          LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON rul.RequirementID = rm.RequirementID
                          LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rm.RequirementID = rl.RequirementID
                          LEFT OUTER JOIN AddressMASter am WITH (NOLOCK) ON rl.AddressID = am.AddressID
                          LEFT OUTER JOIN ZIPCodeMASter zcm WITH (NOLOCK) ON am.ZIPCodeID = zcm.ZIPCodeID
                          LEFT OUTER JOIN CityMASter cm WITH (NOLOCK) ON zcm.CityID = cm.CityID
                          LEFT OUTER JOIN StateMASter sm WITH (NOLOCK) ON cm.StateID = sm.StateID
                          LEFT OUTER JOIN JobTitleMASter jt WITH (NOLOCK) ON rm.JobTitleID = jt.JobTitleID
                          LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
                     WHERE rul.IsTLApproved = 1
                           AND rul.IsRCApproved = 1
                           AND NOT EXISTS
                     (
                         SELECT 1
                         FROM RequirementPipelinetxn WITH (NOLOCK)
                         WHERE PipeLinedRequirementID = RM.RequirementID
                     )
                           AND (((@ClientID IS NOT NULL
                                  AND @ClientID <> ''
                                  AND @ClientID > 0)
                                 AND (RM.ClientID = @ClientID))
                                OR ((@ClientID IS NULL
                                     OR @ClientID = ''
                                     OR @ClientID = 0)
                                    AND 1 = 1))
                           AND (((@MyAssignID IS NOT NULL
                                  AND @MyAssignID <> ''
                                  AND @MyAssignID > 0)
                                 AND (EXISTS
                                     (
                                         SELECT 1
                                         FROM RequirementAssignTxn a WITH (NOLOCK)
                                         WHERE a.RequirementID = RM.RequirementID
                                               AND a.UserID = @MyAssignID
                                     )))
                                OR ((@MyAssignID IS NULL
                                     OR @MyAssignID = ''
                                     OR @MyAssignID = 0)
                                    AND 1 = 1))
                           AND ((((@AllAssign <> 0
                                   AND @AllAssign IS NOT NULL
                                   AND @AllAssign > 0)
                                  AND EXISTS
                                 (
                                     SELECT 1
                                     FROM RequirementAssignTxn a WITH (NOLOCK)
                                     WHERE a.RequirementID = RM.RequirementID
                                 )
                                  AND EXISTS
                                 (
                                     SELECT 1
                                     FROM RequirementStatusTxn a WITH (NOLOCK)
                                     WHERE a.RequirementID = RM.RequirementID
                                           AND StatusID = 1
                                 )))
                                OR ((@AllAssign IS NULL
                                     OR @AllAssign = ''
                                     OR @AllAssign = 0)
                                    AND 1 = 1))
                           AND (((@AllOpen <> 0
                                  AND @AllOpen IS NOT NULL
                                  AND @AllOpen > 0)
                                 AND EXISTS
                                (
                                    SELECT 1
                                    FROM RequirementStatusTxn a WITH (NOLOCK)
                                    WHERE a.RequirementID = RM.RequirementID
                                          AND StatusID = 1
                                ))
                                OR ((@AllOpen IS NULL
                                     OR @AllOpen = ''
                                     OR @AllOpen = 0)
                                    AND 1 = 1))
                           AND (((@ClientAccountTypeID <> ''
                                  AND @ClientAccountTypeID IS NOT NULL
                                  AND @ClientAccountTypeID > 0)
                                 AND CLM.ClientAccountTypeID = @ClientAccountTypeID)
                                OR ((@ClientAccountTypeID IS NULL
                                     OR @ClientAccountTypeID = ''
                                     OR @ClientAccountTypeID = 0)
                                    AND 1 = 1))
                           AND (((@CandidateID <> ''
                                  AND @CandidateID IS NOT NULL
                                  AND @CandidateID > 0)
                                 AND EXISTS
                                (
                                    SELECT 1
                                    FROM Selection S WITH (NOLOCK)
                                    WHERE S.RequirementID = RM.RequirementID
                                          AND S.CandidateID = @CandidateID
                                ))
                                OR ((@CandidateID IS NULL
                                     OR @CandidateID = ''
                                     OR @CandidateID = 0)
                                    AND 1 = 1))
                     ORDER BY RM.RequirementID DESC;
                 END;
             ELSE
             IF(@PipelinedRequirement = 1)
                 BEGIN
                     SELECT RM.RequirementID,
                            RM.RequirementCode,
                            cm.CityName,
                            sm.StateShortName AS StateName,
                            zcm.ZIPCode,
                            jt.JobTitleText
                     FROM REQUIREMENTMASTER RM WITH (NOLOCK)
                          LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON rul.RequirementID = rm.RequirementID
                          LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rm.RequirementID = rl.RequirementID
                          LEFT OUTER JOIN AddressMASter am WITH (NOLOCK) ON rl.AddressID = am.AddressID
                          LEFT OUTER JOIN ZIPCodeMASter zcm WITH (NOLOCK) ON am.ZIPCodeID = zcm.ZIPCodeID
                          LEFT OUTER JOIN CityMASter cm WITH (NOLOCK) ON zcm.CityID = cm.CityID
                          LEFT OUTER JOIN StateMASter sm WITH (NOLOCK) ON cm.StateID = sm.StateID
                          LEFT OUTER JOIN JobTitleMASter jt WITH (NOLOCK) ON rm.JobTitleID = jt.JobTitleID
                          LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
                          INNER JOIN
                     (
                         SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
                                PipeLinedRequirementID,
                                IsActive
                         FROM RequirementPipelineTxn WITH (NOLOCK)
                     ) X ON X.RN = 1
                            AND X.PipeLinedRequirementID = RM.RequirementID
                     WHERE rul.IsTLApproved = 1
                           AND rul.IsRCApproved = 1
                           AND X.IsActive = 1
                           AND (((@ClientID IS NOT NULL
                                  AND @ClientID <> ''
                                  AND @ClientID > 0)
                                 AND (RM.ClientID = @ClientID))
                                OR ((@ClientID IS NULL
                                     OR @ClientID = ''
                                     OR @ClientID = 0)
                                    AND 1 = 1))
                           AND (((@MyAssignID IS NOT NULL
                                  AND @MyAssignID <> ''
                                  AND @MyAssignID > 0)
                                 AND (EXISTS
                                     (
                                         SELECT 1
                                         FROM RequirementAssignTxn a WITH (NOLOCK)
                                         WHERE a.RequirementID = RM.RequirementID
                                               AND a.UserID = @MyAssignID
                                     )))
                                OR ((@MyAssignID IS NULL
                                     OR @MyAssignID = ''
                                     OR @MyAssignID = 0)
                                    AND 1 = 1))
                           AND (((@ClientAccountTypeID <> ''
                                  AND @ClientAccountTypeID IS NOT NULL
                                  AND @ClientAccountTypeID > 0)
                                 AND CLM.ClientAccountTypeID = @ClientAccountTypeID)
                                OR ((@ClientAccountTypeID IS NULL
                                     OR @ClientAccountTypeID = ''
                                     OR @ClientAccountTypeID = 0)
                                    AND 1 = 1))
                           AND (((@CandidateID <> ''
                                  AND @CandidateID IS NOT NULL
                                  AND @CandidateID > 0)
                                 AND EXISTS
                                (
                                    SELECT 1
                                    FROM Selection S WITH (NOLOCK)
                                    WHERE S.RequirementID = RM.RequirementID
                                          AND S.CandidateID = @CandidateID
                                ))
                                OR ((@CandidateID IS NULL
                                     OR @CandidateID = ''
                                     OR @CandidateID = 0)
                                    AND 1 = 1))
                     ORDER BY RM.RequirementID DESC;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

