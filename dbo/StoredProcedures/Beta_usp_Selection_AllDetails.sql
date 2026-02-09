CREATE PROCEDURE [Beta_usp_Selection_AllDetails] 
--	Author		: Haresh Kyada
--	CreatedOn	: 11/12/2018
--	Description	: Selection all details...............				
--	Parameters	: EXEC  [dbo].[Beta_usp_Selection_AllDetails] 1, 10947904 
--				: EXEC  [dbo].[Beta_usp_Selection_AllDetails] 0, 1,25
--				: EXEC  [dbo].[Beta_usp_Selection_AllDetails] 0, 1,64645--no data
					
@CompanyID     TINYINT = 0,
@SelectionID   INT     = 0,
@RequirementID INT     = 0,
@CandidateID   INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT s.SelectionID,
                    iTX.InterviewID,
                    s.SelectionDate,
                    ss.SingleSelectionID,
                    ss.ActionID,
                    cm.CandidateID,
                    cm.FirstName,
                    cm.LastName,
                    NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), '') AS CandidateName,
                    NULLIF(FirstName, ' ') AS SMSCandidateName,
                    cm.Email AS 'CandidateEmail',
                    cm.Birthdate AS 'CandidateBirthdate',
                    CandidatePhone = COALESCE(cm.Mobile, cm.home, cm.work, cm.OtherPhoneNumber),
                    rm.RequirementID,
                    IsPipelineRequirement = CASE
                                                WHEN EXISTS
					(
					    SELECT 1
					    FROM RequirementPipelineTxn WITH (NOLOCK)
					    WHERE PipeLinedRequirementID = rm.RequirementID
					)
                                                THEN 1
                                                ELSE 0
                                            END		, ---Task 1467
                    rm.RequirementCode,
                    rm.ClientJobCode,
                    rm.RequirementJobDescription,
                    rm.RequirementOpenDate,
                    rm.RequirementDuration,
                    RequirementContractType = CASE
                                                  WHEN SS.ActionID = 2
                                                  THEN  ----WHEN GENERATE EMAIL ON PROSPECTIVE LEVEL DEISPLAY CONTRACT TYPE FROM PRSPECTIVE
					(
					    SELECT ctm.ContractTypeText
					    FROM ContractTypeMaster CTM WITH (NOLOCK)
						    INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = SS.SelectionID
						    INNER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = ms.MultipleSelectionID
						    INNER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID
					    WHERE CTM.ContractTypeID = PM.ContractTypeID
					)
                                                  ELSE STUFF(
                                                            (
                                                                SELECT ', '+ctm.ContractTypeText
                                                                FROM RequirementContractTypeTxn rct WITH (NOLOCK)
                                                                     INNER JOIN ContractTypeMaster ctm WITH (NOLOCK) ON ctm.ContractTypeID = rct.ContractTypeID
                                                                WHERE rct.RequirementID = rm.RequirementID
                                                                FOR XML PATH(''), TYPE
                                                            ).value('.', 'NVARCHAR(MAX)'), 1, 2, ' ') --as 'RequirementContractType'
                                              END,
                    RequirementLocation = CONCAT(NULLIF(ram.Address1, ''), +','+ram.Address2),
                    COALESCE(rCT.CityName+',', '')+COALESCE(rSM.StateShortName+',', '')+rzcm.ZIPCode AS 'RequirementAddress',
                    NULLIF(rCT.CityName, '') AS ReqCityName,
                    rst.RequirementHoursPerWeek,
                    rst.RequirementShiftTimingFrom+' - '+rst.RequirementShiftTimingTo AS 'RequirementShiftTime',
                    jtm.JobTypeText AS 'RequirementJobType',
                    jtlm.JobTitleText AS 'RequirementJobTitle',
                    clm.ClientID,
                    clm.ClientName,
					(
					    SELECT ms.MultipleSelectionID
					    FROM MultipleSelection ms WITH (NOLOCK)
					    WHERE ms.SelectionID = s.SelectionID
							AND ActionTaken = 3--'submission stage'
					) AS 'SubmissionMultipleSelectionID',
					(
					    SELECT TOP 1 cra.ClientCRAEmail
					    FROM ClientCRA cra WITH (NOLOCK)
					    WHERE cra.ClientID = clm.ClientID
					) AS 'ClientCRAEmail',
                    COALESCE(clam.Address1+',', '')+COALESCE(clCT.CityName+',', '')+COALESCE(clSM.StateShortName+',', '')+clzcm.ZIPCode AS ClientAddress,
					(
					    SELECT TOP 1 rmngrfm.Email
					    FROM UserMaster rmngr WITH (NOLOCK)
						    LEFT OUTER JOIN FromEmailMaster rmngrfm WITH (NOLOCK) ON rmngrfm.UserID = rmngr.UserID
					    WHERE rmngrfm.IsActive = 1
							AND rmngr.UserID = rut.RequirementManager
							AND rmngrfm.ClientAccountTypeID = clm.ClientAccountTypeID
					) AS 'RequirementManagerEmail',
					(
					    SELECT TOP 1 rtlfm.Email
					    FROM UserMaster rtl WITH (NOLOCK)
						    LEFT OUTER JOIN FromEmailMaster rtlfm WITH (NOLOCK) ON rtl.UserID = rtlfm.UserID
					    WHERE rtlfm.IsActive = 1
							AND rtl.UserID = rut.TeamLead
							AND rtlfm.ClientAccountTypeID = clm.ClientAccountTypeID
					) AS 'TeamLeadEmail',
                    AMS.AccountManagerEmail,
                    AMs.AMDisplayUserName,
                    AMs.AMExtension,
                    clm.IsSubmissionConfirmationRequired,
                    SCD.SubmissionConfirmedDetailID,
                    rd.CreatedDate AS RDCreatedDate,
                    sm.PayRateToCandidate AS PayRateToCandidate,
                    sm.PayRateTypeID AS PayRateTypeID,
                    sm.IsRTS,
                    PortalNameID =
					(
					    SELECT PortalNameID
					    FROM CandidatePortal CP WITH (NOLOCK)
					    WHERE cp.CandidateID = S.CandidateID
							AND CP.PortalNameID = 18
					)
             FROM Selection s WITH (NOLOCK)
                  LEFT OUTER JOIN SingleSelection ss WITH (NOLOCK) ON ss.SelectionID = s.SelectionID
                  INNER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
                  INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
                  LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
                  LEFT OUTER JOIN AddressMaster ram WITH (NOLOCK) ON ram.AddressID = rl.AddressID
                  LEFT OUTER JOIN ZIPCodeMaster rzcm WITH (NOLOCK) ON ram.ZIPCodeID = rzcm.ZIPCodeID
                  LEFT OUTER JOIN CityMASter rCT WITH (NOLOCK) ON rCT.CityID = rZCM.CityID
                  LEFT OUTER JOIN StateMASter rSM WITH (NOLOCK) ON rSM.StateID = rCT.StateID
                  LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
                  LEFT OUTER JOIN ClientAddressTxn catxn WITH (NOLOCK) ON catxn.ClientID = clm.ClientID
                  LEFT OUTER JOIN AddressMaster clam WITH (NOLOCK) ON clam.AddressID = catxn.AddressID
                  LEFT OUTER JOIN ZIPCodeMaster clzcm WITH (NOLOCK) ON clam.ZIPCodeID = clzcm.ZIPCodeID
                  LEFT OUTER JOIN CityMASter clCT WITH (NOLOCK) ON clCT.CityID = clZCM.CityID
                  LEFT OUTER JOIN StateMASter clSM WITH (NOLOCK) ON clSM.StateID = clCT.StateID
                  LEFT OUTER JOIN RequirementShiftTimings rst WITH (NOLOCK) ON rm.RequirementID = rst.RequirementID
                  LEFT OUTER JOIN JobTypeMaster jtm WITH (NOLOCK) ON rm.JobTypeID = jtm.JobTypeID
                  LEFT OUTER JOIN JobTitleMaster jtlm WITH (NOLOCK) ON jtlm.JobTitleID = rm.JobTitleID
                  LEFT OUTER JOIN RequirementDates rd WITH (NOLOCK) ON rd.RequirementID = rm.RequirementID
                  LEFT OUTER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID
                  LEFT OUTER JOIN SubmissionConfirmedDetail SCD WITH (NOLOCK) ON SCD.SelectionID = s.SelectionID
                  LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = s.SelectionID
                                                                        AND MS.ActionTaken = 3
                  LEFT OUTER JOIN SubmissionTXN STX WITH (NOLOCK) ON STX.MultipleSelectionID = MS.MultipleSelectionID
                  LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = STX.SubmissionID
                  LEFT OUTER JOIN MultipleSelection MSInterview WITH (NOLOCK) ON MSInterview.SelectionID = s.SelectionID
                                                                                 AND MSInterview.ActionTaken = 5
                  LEFT OUTER JOIN InterviewTXN iTX WITH (NOLOCK) ON iTX.MultipleSelectionID = MSInterview.MultipleSelectionID
                  LEFT OUTER JOIN
             (
                 SELECT AM.UserID,
                        rcuctxn.ClientAccountTypeID,
                        rcfm.Email AS 'AccountManagerEmail',
                        AM.DisplayUserName AS 'AMDisplayUserName',
                        AM.Extension AS 'AMExtension'
                 FROM UserMaster AM WITH (NOLOCK)
                      LEFT OUTER JOIN UserCompanyTxn rcuctxn WITH (NOLOCK) ON rcuctxn.UserID = AM.UserID
                      LEFT OUTER JOIN FromEmailMaster rcfm WITH (NOLOCK) ON rcfm.FromEmailID = rcuctxn.FromEmailID
                 WHERE AM.IsActive = 1
             ) AS AMS ON AMs.UserID = rut.AccountManager
                         AND AMS.ClientAccountTypeID = clm.ClientAccountTypeID -- Added by Nehal
		
             WHERE s.CompanyID = @CompanyID
                   AND (((@SelectionID <> 0
                          AND @SelectionID IS NOT NULL)
                         AND s.SelectionID = @SelectionID)
                        OR (s.CandidateID = @CandidateID
                            AND s.RequirementID = @RequirementID));
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

