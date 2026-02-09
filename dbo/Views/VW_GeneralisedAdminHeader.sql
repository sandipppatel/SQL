CREATE VIEW [dbo].[VW_GeneralisedAdminHeader]  
AS  
SELECT        ms.MultipleSelectionID, ss.SelectionID, CM.CandidateID, RM.RequirementID, JTM.JobTitleID, cms.ClientID, cct.ClientContactTxnID, AM.ActionID, um.UserID, RUt.ResourceCoordinator, ReqLoc.AddressID, CMs.IsVisible,CMs.ClientName,
cct.ClientContactName, cct.ContactNumber, RM.RequirementCode, CM.FirstName, CM.LastName, CM.Email, CM.Home, CM.Mobile, CM.Fax, CM. WORK, CM.WorkExt, 
(SELECT TOp 1 SourceText FROM CandidateSourceMaster WITH(NOLOCK) WHERE CandidateSourceMasterID = CM.CandidateSourceMasterID) AS SourceText,(CASE WHEN CM.CompanyID = -1 AND CM.ClientID = -1 THEN CM.OtherCandidateSource WHEN CM.CompanyID = -1 AND CM.ClientID = 0 THEN CM.OtherCandidateSource WHEN CM.ClientID > 0 AND CM.CandidateSourceTxnID = 6 THEN CMs.ClientName  
                                    -- WHEN CM.CandidateSourceMasterID = 12 THEN 'Website application'          
                                    WHEN CM.CandidateSourceTxnID = 7 THEN CM.OtherCandidateSource WHEN CM.CandidateSourceTxnID = 9 AND CM.AssignedJobCoach <> 0 THEN (Select DisplayUserName FROM UserMaster WITH (NOLOCK) WHERE UserID = CM.AssignedJobCoach) 
WHEN CM.ClientID > 0 AND CM.CandidateSourceTxnID = 6 THEN CMs.ClientName WHEN CM.CompanyID > 0 AND CM.CandidateSourceTxnID in(3,4) THEN COMs.CompanyName ELSE '' END) AS SecondarySourceText, am.ActionName, ms.ActionTakenDate, UM.DisplayUserName, JTM.JobTitleText, CM.CompanyID, RM.ClientJobCode, MS.ActionTaken, RST.StatusID, ReqLoc.CityID, RUT.AccountManager, S.CompanyID AS 'SCompanyID', RM.CostCenterNumber, RM.DepartmentID, ReqLoc.StateID, CM.EmployeeSID,CM.CandidateCode FROM Selection S WITH (NOLOCK) 
INNER JOIN  
                         SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID INNER JOIN  
                         MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID /*-- INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID*/ INNER JOIN  
                         CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID INNER JOIN  
                         RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID INNER JOIN  
                         RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID INNER JOIN  
                         JobTitleMaster JTM ON JTM.JobTitleID = RM.JobTitleID INNER JOIN  
                         ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID  
                       left JOIN CompanyMaster COMs WITH (NOLOCK) ON COMs.CompanyID = CM.CompanyID LEFT JOIN  
                         RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID LEFT JOIN  
                         ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID INNER JOIN  
                         ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID LEFT JOIN  
                         RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID /*left join UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator*/ LEFT JOIN  
                         vw_RequirementLocation ReqLoc WITH (NOLOCK) ON ReqLoc.RequirementID = RM.RequirementID LEFT JOIN  
                         UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID

GO

