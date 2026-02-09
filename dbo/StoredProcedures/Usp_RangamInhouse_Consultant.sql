
CREATE PROCEDURE [Usp_RangamInhouse_Consultant] 

/*
	Author		:	Shailesh Desai
	Update date	:	13-March-2018
	Description	:	Get Rangam Inhouse Hired Candidate list details...................
 					
	Parameters	:	Exec [Usp_Report_HiredCandidate]   1,50,1,N'2016-07-01',N'2016-07-30'
 	
 	Exec [Usp_RangamInhouse_Consultant]   1, 500,3,N'2016-10-01',N'2016-10-31'
 	
*/
--Declare
@PageNo   INT = 1,
@PageSize INT = 20
AS
     BEGIN
         BEGIN TRY
             --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             SELECT CASE
                        WHEN HSM.HiringStatusID = 2
                        THEN CASE
                                 WHEN EPSD.EmploymentProjectStatusMasterID NOT IN(1)
                                 THEN 4
                                 ELSE HSM.HiringStatusID
                             END
                        ELSE HSM.HiringStatusID
                    END StatusText,
                    S.SelectionID,
                    SS.ActionID,
                    CC.CandidateID,
                    CC.FirstName,
                    CC.LastName,
                    CC.Email,
				--,CASE WHEN HBDC.ApplicableSSN is null then CM.SSN else HBDC.ApplicableSSN END as SSN				
                    vca.StateShortName,
                    vca.StateName,
                    vca.CityName,
                    vca.ZIPCode,
				--,coalesce(vca.CityName +',','')+ coalesce(vca.StateShortName +',','')   + isnull(vca.ZIPCode, '') AS [Address]
                    CONCAT(NULLIF(CONCAT(CC.Home, CHAR(44)), ''), NULLIF(CONCAT(CC.Mobile, CHAR(44)), ''), NULLIF(CONCAT(CC.Work, CHAR(44)), '')) AS [ContactNumber],
                    CASE
                        WHEN slc.SickCity IS NULL
                        THEN slc.SickState
                        ELSE slc.SickCity
                    END AS SickLeaveActCityOrState,
                    RM.RequirementID,
                    RM.RequirementCode,
                    JTM.JobTitleText,
                    CM.ClientID,
                    CM.ClientName,
                    CCTx.ClientContactName,
                    OfferAcceptedStartDate = CONVERT(    VARCHAR(12), OAM.OfferAcceptedStartDate, 101),
                    OfferAcceptedEndDate = CONVERT(      VARCHAR(12), ISNULL(enddate.EmploymentEndDate, OAM.OfferAcceptedEndDate), 101),
                    OAM.OfferAcceptedID,
                    EOATXN.EmploymentOATXNID,
                    STUFF(
                         (
                             SELECT '-**-'+vcd.DocumentName
                             FROM vw_ConsultantPendingDocument vcd
                             WHERE vcd.ContractTypeID = OAM.ContractTypeID
                                   AND vcd.ClientID = CM.ClientID
                                   AND vcd.ClientDocumentOnContractID NOT IN
                             (
                                 SELECT isnull(ClientDocumentOnContractID, 0)
                                 FROM ClientHiringDocument CHM WITH (NOLOCK)
                                 WHERE chm.EmploymentOATXNID = E.EmploymentOATXNID
                             )
                             FOR XML PATH('')
                         ), 1, 0, '') AS 'PendingDocument',
                    CM.ClientAccountTypeID,
                    ACname.DisplayUserName AS AccountManager,
                    HiringManager = STUFF(
                                         (
                                             SELECT ','+s.ClientHiringManagerName
                                             FROM ClientHiringManagerMaster s WITH (NOLOCK)
                                                  INNER JOIN RequirementHiringManagerTxn rhTxn WITH (NOLOCK) ON rhTxn.ClientHiringManagerID = s.ClientHiringManagerID
                                             WHERE rhTxn.RequirementID = rm.RequirementID
                                             FOR XML PATH('')
                                         ), 1, 1, ''), 
                                         --,HiringManager.ClientHiringManagerID

                    CASE
                        WHEN(DATEADD(day, 90, E.EmploymentStartDate) <= GETDATE())
                        THEN 1
                        ELSE 0
                    END AS IsEligibleHealthInsurance, 
				
                                         --COUNT(0) Over()as TotalCount
                                         --,ISNULL(convert(varchar(12),RR.BillRateFromClient) +'/'+PRM.PayRateTypeText,'') as 'BillRateFromClient'
                                         --,ISNULL(convert(varchar(12),RR.PayRateToCandidate) +'/'+PRM.PayRateTypeText,'') as 'PayRateToCandidate'
                    ISNULL(CONVERT(                    VARCHAR(12), E.BillRate)+'/'+PRM.PayRateTypeText, '0.00/Hourly') AS 'BillRateFromClient',
                    ISNULL(CONVERT(                    VARCHAR(12), E.PayRate)+'/'+PRM.PayRateTypeText, '0.00/Hourly') AS 'PayRateToCandidate',
                    EmploymentStartDate = CONVERT(       VARCHAR(12), E.EmploymentStartDate, 101),
                    EmploymentExpectedEndDate = CONVERT( VARCHAR(12), enddate.EmploymentEndDate, 101),
                    FlagID =
					(
					    SELECT FlagID AS EEDate
					    FROM CandidateFlag CF WITH (NOLOCK)
					    WHERE cf.FlagID = 6
							AND cf.CandidateID = CC.CandidateID
					), ---------- Eligible for 401K -------
                    ESD.SupervisorName,
                    COUNT(1) OVER() AS TotalCount,
                    DateOfBirth = CASE
                                      WHEN 1900 = DATEPART(year, CC.Birthdate)
                                      THEN CONVERT(               VARCHAR(5), CC.Birthdate, 101)
                                      ELSE CONVERT(VARCHAR(12), CC.Birthdate, 101)
                                  END,
                    E.EmploymentID,
                    CatM.CategoryName AS RequirementCategory,
                    ISNULL(GM.GenderText, '--') AS GenderText,
                    ISNULL(HRM.HumanRaceText, '--') AS HumanRaceText,
                    isnull(CAST((DATEDIFF(m, CONVERT(                    VARCHAR(12), E.EmploymentStartDate, 101), GETDATE()) / 12) AS VARCHAR), 0)+' Y & '+isnull(CAST((DATEDIFF(m, CONVERT(VARCHAR(12), E.EmploymentStartDate, 101), GETDATE()) % 12) AS VARCHAR), 0)+' M' AS Tenure, -- Added by Nehal for Export	
                    EPSM.EmploymentProjectStatusText,
                    HSM.HiringStatusText
             FROM OfferAcceptedMaster OAM WITH (NOLOCK)
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                  INNER JOIN CategoryMaster CatM WITH (NOLOCK) ON CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
                  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                  LEFT JOIN UserMaster RCName WITH (NOLOCK) ON RCName.UserID = RUT.ResourceCoordinator
                  LEFT JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager
                  INNER JOIN CandidateMaster CC WITH (NOLOCK) ON CC.CandidateID = S.CandidateID
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
                  LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON CP.CandidateID = CC.CandidateID
                  LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
                  LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID = E.GenderID
                  LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID = E.HumanRaceID
                  LEFT JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON PRM.PayRateTypeID = e.PayRateTypeID
                  LEFT JOIN EmploymentSupervisorDetail ESD WITH (NOLOCK) ON ESD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  LEFT JOIN
             (
                 SELECT EmploymentOATXNID,
                        EmploymentExpectedEndDate AS EmploymentEndDate,
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                 FROM EmploymentEnd
             ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                          AND enddate.destrank = 1
                  LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
                  LEFT JOIN vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
                  LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID = CC.CandidateID
                  LEFT JOIN vw_AddressDetail CAD WITH (NOLOCK) ON CAD.AddressID = CCT.AddressID
                  LEFT JOIN ZIPCodeMaster rzm WITH (NOLOCK) ON rzm.ZIPCodeID = AD.ZIPCodeID
                  LEFT JOIN CityMaster rcm WITH (NOLOCK) ON rcm.CityID = rzm.CityID
                  LEFT JOIN View_Candidate_Address vca WITH (NOLOCK) ON vca.CandidateID = CC.CandidateID
                  LEFT JOIN vw_SickLeaveAct slc ON slc.StateID = (CASE
                                                                      WHEN
                                                                 (
                                                                     SELECT COUNT(0)
                                                                     FROM vw_SickLeaveAct
                                                                     WHERE CityID = rcm.CityID
                                                                 ) = 0
                                                                 AND
                                                                 (
                                                                     SELECT COUNT(0)
                                                                     FROM vw_SickLeaveAct
                                                                     WHERE CityID = vca.CityID
                                                                 ) = 0
                                                                      THEN rcm.StateID
                                                                      ELSE 0
                                                                  END)
                                                   OR (slc.CityID = CASE
                                                                        WHEN rcm.StateID = 35
                                                                             OR vca.StateID = 35
                                                                        THEN 35
                                                                        ELSE CASE
                                                                                 WHEN
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM vw_SickLeaveAct
                                                          WHERE CityID = rcm.CityID
                                                      ) = 0
                                                      AND
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM vw_SickLeaveAct
                                                          WHERE StateID = rcm.StateID
                                                      ) = 0
                                                      AND vca.CityID = slc.CityID
                                                                                 THEN vca.CityID
                                                                                 ELSE CASE
                                                                                          WHEN
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM vw_SickLeaveAct
                                                          WHERE CityID = vca.CityID
                                                      ) != 0
                                                      AND rcm.CityID <> slc.CityID
                                                                                          THEN CASE
                                                                                                   WHEN
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM vw_SickLeaveAct
                                                          WHERE StateID = rcm.StateID
                                                      ) != 0
                                                      AND
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM vw_SickLeaveAct
                                                          WHERE StateID = vca.StateID
                                                      ) != 0
                                                                                                   THEN NULL
                                                                                                   ELSE rcm.CityID
                                                                                               END
                                                                                          ELSE vca.CityID
                                                                                      END
                                                                             END
                                                                    END)
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementUserTxn RUM WITH (NOLOCK) ON RUM.RequirementID = RM.RequirementID
                  LEFT JOIN ClientContactTxn CCTx WITH (NOLOCK) ON CCTx.ClientContactTxnID = RVM.ClientContactTxnID
             WHERE OAM.HiringStatusID IN(2, 3)
                  AND SS.ActionID = 7
                  AND Ms.ActionTaken = 7
                  AND CM.ClientID = 110;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

