
CREATE PROCEDURE [Beta_usp_Report_HeadCountDetail]

/*
Author	  : Shailesh Desai
Created By  : 06th May 2024
Description : Headcount Detail calculation
*/

@sDate        DATETIME     = NULL,
@eDate        DATETIME     = NULL,
@ClientID	  INT		   = 0,
@CountryID		  INT = 1

AS
     BEGIN
         BEGIN TRY
             SELECT 
                    S.SelectionID,
                    SS.ActionID,
                    CM.CandidateID,
                    CM.FirstName,
                    CM.LastName,
                    CM.Email,
                    CONCAT(NULLIF(CONCAT(CM.Home, CHAR(44)), ''), NULLIF(CONCAT(CM.Mobile, CHAR(44)), ''), NULLIF(CONCAT(CM.Work, CHAR(44)), '')) AS [ContactNumber],
                    RM.RequirementID,
                    RM.RequirementCode,
                    JTM.JobTitleText,
                    CL.ClientID,
                    CL.ClientName,
                    OfferAcceptedStartDate = ISNULL(CONVERT(    VARCHAR(12), OAM.OfferAcceptedStartDate, 101), OfferAcceptedStartDate),
                    OfferAcceptedEndDate = ISNULL(CASE
                                                      WHEN YEAR(enddate.EEDate) = 5000
                                                           OR enddate.EEDate IS NULL
                                                      THEN '--'--CONVERT(VARCHAR(12), OAM.OfferAcceptedEndDate , 101)  
                                                      ELSE CONVERT(      VARCHAR(12), enddate.EEDate, 101)
                                                  END, OAM.OfferAcceptedEndDate),
                    OAM.OfferAcceptedID,
                    EOTxn.EmploymentOATXNID,
                    ISNULL(CONVERT(                    VARCHAR(12), E.BillRate), '00.00') AS 'BillRateFromClient',
                    ISNULL(CONVERT(                    VARCHAR(12), E.PayRate), '00.00') AS 'PayRateToCandidate',
                    EmploymentStartDate = CONVERT(       VARCHAR(12), E.EmploymentStartDate, 101),
                    EmploymentExpectedEndDate = CASE
                                                    WHEN YEAR(enddate.EEDate) = 5000
                                                         OR enddate.EEDate IS NULL
                                                    THEN '-'
                                                    ELSE CONVERT( VARCHAR(12), enddate.EEDate, 101)
                                                END,
                    EPSM.EmploymentProjectStatusText AS [EmploymentProjectStatus],
                    SC.SubClientDescription,
                    AD.CityName AS ReqLocation,
                    XX.SubmittedUser
             FROM Selection S WITH (NOLOCK)
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID --LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                  LEFT JOIN RequirementSubClientTxn RSCT WITH (NOLOCK) ON RSCT.RequirementID = RM.RequirementID
                  LEFT JOIN SubClient SC WITH (NOLOCK) ON SC.SubClientID = RSCT.SubClientID
                                                          AND SC.ClientID = CL.ClientID --Added by Drashti on 18th Jan 2018 for SubClient Filter	
                  INNER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSM.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
                  LEFT JOIN RequirementLocation RL WITH (nolock) ON rl.RequirementID = RM.RequirementID
                  LEFT JOIN vw_AddressDetail AD WITH (nolock) ON ad.AddressID = RL.AddressID
                  LEFT JOIN
             (
                 SELECT UM1.displayUserName AS SubmittedUser,
                        --Sm1.Availability,
                        MS1.Selectionid
                 FROM MultipleSelection MS1 WITH (NOLOCK)
                      INNER JOIN SubmissionTXN ST1 WITH (NOLOCK) ON ST1.MultipleSelectionID = MS1.MultipleSelectionID
                      INNER JOIN SubmissionByUser SBU1 WITH (NOLOCK) ON SBU1.submissionId = ST1.SubmissionID
                      INNER JOIN UserMaster UM1 WITH (NOLOCK) ON UM1.UserID = SBU1.UserId
                      INNER JOIN SubmissionMaster SM1 WITH (NOLOCK) ON SM1.submissionId = ST1.SubmissionID
                 WHERE MS1.ActionTaken = 3
             ) XX ON MS.Selectionid = XX.Selectionid
                  LEFT OUTER JOIN
             (
                 SELECT EmploymentOATXNID,
                        EmploymentExpectedEndDate AS EEDate,
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                 FROM EmploymentEnd
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                          AND enddate.destrank = 1
             WHERE SS.ActionID = 7
				   AND RM.CountryID = @CountryID
                   AND MS.ActionTaken = 7
                   AND HSM.HiringStatusID = 2                   
                   AND EPSD.EmploymentProjectStatusMasterID IS NOT NULL
				   AND (CAST(E.EmploymentStartDate AS DATE)  <= @eDate
                   AND CAST(enddate.EEDate AS DATE) >= @sDate)                   
                   AND ((@ClientID IS NULL
                         OR @ClientID = '')
                        AND 1 = 1
                        OR @ClientID IS NOT NULL
                        AND @ClientID <> ''
                        AND RM.ClientID = @ClientID)
                   
         END TRY
         BEGIN CATCH
             IF(@@ERROR <> 0)
                 BEGIN
                     EXEC uspErrorHandling;
                 END;
         END CATCH;
     END;

GO

