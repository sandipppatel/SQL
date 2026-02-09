CREATE VIEW [dbo].[VW_SC_GeneralisedAdminHeader]     
WITH SCHEMABINDING     
AS      
SELECT          
  ms.MultipleSelectionID,     
  ss.SelectionID,     
  CM.CandidateID,     
  RM.RequirementID,     
  JTM.JobTitleID,     
  cms.ClientID,    
  cct.ClientContactTxnID,     
  AM.ActionID,     
  um.UserID,     
  RUt.ResourceCoordinator,     
  AdM.AddressID,     
  CMs.IsVisible,    
  CMs.ClientName,     
  ISNULL(cct.ClientContactName, '--') AS VendorManager,    
  ISNULL(cct.ContactNumber, '') AS ContactNumber  ,   
  RM.RequirementCode,    
  CM.FirstName,     
  CM.LastName,   
  ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,      
  CM.Email,     
  CM.Home,     
  CM.Mobile,     
  CM.Fax,     
  CM. WORK,     
  CM.WorkExt,     
  (SELECT TOp 1 SourceText FROM [dbo].CandidateSourceMaster WHERE CandidateSourceMasterID = CM.CandidateSourceMasterID) AS SourceText,    
  (CASE WHEN CM.CompanyID = -1 AND CM.ClientID = -1 THEN CM.OtherCandidateSource     
    WHEN CM.CompanyID = -1 AND CM.ClientID = 0 THEN CM.OtherCandidateSource     
    WHEN CM.ClientID > 0 AND CM.CandidateSourceTxnID = 6 THEN CMs.ClientName      
                                    -- WHEN CM.CandidateSourceMasterID = 12 THEN 'Website application'              
                WHEN CM.CandidateSourceTxnID = 7 THEN CM.OtherCandidateSource     
    WHEN CM.CandidateSourceTxnID = 9 AND CM.AssignedJobCoach <> 0 THEN (Select DisplayUserName FROM [dbo].UserMaster WITH (NOLOCK) WHERE UserID = CM.AssignedJobCoach)     
    WHEN CM.ClientID > 0 AND CM.CandidateSourceTxnID = 6     
     THEN CMs.ClientName WHEN CM.CompanyID > 0 AND CM.CandidateSourceTxnID in(3,4)     
     THEN COMs.CompanyName ELSE '' END) AS SecondarySourceText,    
   am.ActionName AS CurrentAction,     
   ms.ActionTakenDate,     
   UM.DisplayUserName,     
   JTM.JobTitleText,     
   CM.CompanyID,     
   RM.ClientJobCode,    
   MS.ActionTaken,     
   RST.StatusID,     
   CityM.CityID,     
   RUT.AccountManager,    
   S.CompanyID AS 'SCompanyID',    
   RM.CostCenterNumber,     
   RM.DepartmentID, SM.StateID, CM.EmployeeSID,CM.CandidateCode ,  
    HiringManagers = STUFF(    
                                          (    
                                              SELECT CONCAT('; ', CHMM.ClientHiringManagerName)    
                                              FROM dbo.ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN dbo.RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),    
                    HiringManagerLocations = STUFF(    
                                                  (    
                                                      SELECT CASE    
                                                                 WHEN EXISTS    
                                                      (    
                                                          SELECT 1    
                                                          FROM dbo.ClientHiringManagerMaster aCHMM WITH (NOLOCK)    
                                                               LEFT JOIN dbo.ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID    
                                                               LEFT JOIN dbo.AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID    
                                                               LEFT JOIN dbo.ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID    
                                                               LEFT JOIN dbo.CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID    
                        LEFT JOIN dbo.StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID    
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                                      )    
                                                                 THEN '; '+    
                                                      (    
                                                          SELECT TOP 1 ISNULL(NULLIF(CONCAT(CHCM.CityName,     
                CASE WHEN CHCM.CityName <> '' AND CHSM.StateShortName <> '' THEN ', ' ELSE '' END    
                , NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')    
                                         FROM dbo.ClientHiringManagerMaster aCHMM WITH (NOLOCK)    
                                                               LEFT JOIN dbo.ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID    
                  LEFT JOIN dbo.AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID    
                  LEFT JOIN dbo.ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID    
                                                               LEFT JOIN dbo.CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID    
                                                               LEFT JOIN dbo.StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID    
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                                      )    
                                                                 ELSE CONCAT('; ', '--')    
                                                             END    
                                                      FROM dbo.ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                           INNER JOIN dbo.RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                                           LEFT JOIN dbo.ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID    
                                                           LEFT JOIN dbo.AddressMaster CHADM WITH (NOLOCK) ON CHADM.AddressID = CHMCT.AddressID    
                                                           LEFT JOIN dbo.ZIPCodeMaster CHZM WITH (NOLOCK) ON CHZM.ZIPCodeID = CHADM.ZIPCodeID    
                                                           LEFT JOIN dbo.CityMaster CHCM WITH (NOLOCK) ON CHCM.CityID = CHZM.CityID    
                                                           LEFT JOIN dbo.StateMaster CHSM WITH (NOLOCK) ON CHSM.StateID = CHCM.StateID    
                                                      WHERE RM.RequirementID = RHMT.RequirementID    
                                                      FOR XML PATH('')    
                                                  ), 1, 1, ''),    
                    HiringManagerDepartments = STUFF(    
                                                    (    
                                                        SELECT CASE    
                                                                   WHEN EXISTS    
                                                        (    
                                                            SELECT 1    
                                                            FROM dbo.DepartmentMaster DM WITH (NOLOCK)    
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID    
                                                        )    
                                                                   THEN '; '+    
                                                        (    
                 SELECT DM.DepartmentName    
                                                            FROM dbo.DepartmentMaster DM WITH (NOLOCK)    
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID    
                                                        )    
                                                                   ELSE CONCAT('; ', '--')    
                                                               END    
                                                        FROM dbo.ClientHiringManagerMaster CHMM WITH (NOLOCK)    
          INNER JOIN dbo.RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                                WHERE RM.RequirementID = RHMT.RequirementID    
                                                        FOR XML PATH('')    
                                                    ), 1, 1, '')    
   FROM [dbo].Selection S WITH (NOLOCK) INNER JOIN      
            [dbo].SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID INNER JOIN      
            [dbo].MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID /*-- INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID*/ INNER JOIN      
            [dbo].CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID INNER JOIN      
            [dbo].RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID INNER JOIN      
            [dbo].RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID INNER JOIN      
            [dbo].JobTitleMaster JTM ON JTM.JobTitleID = RM.JobTitleID INNER JOIN      
            [dbo].ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID      
   left JOIN [dbo].CompanyMaster COMs WITH (NOLOCK) ON COMs.CompanyID = CM.CompanyID LEFT JOIN      
                         [dbo].RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID LEFT JOIN      
                         [dbo].ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID INNER JOIN      
                         [dbo].ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID LEFT JOIN      
                         [dbo].RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID /*left join UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator*/ LEFT JOIN      
                         dbo.RequirementLocation AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID LEFT OUTER JOIN      
                         dbo.AddressMaster AS AdM WITH (NOLOCK) ON RL.AddressID = AdM.AddressID LEFT OUTER JOIN      
                         dbo.ZIPCodeMaster AS ZCM WITH (NOLOCK) ON AdM.ZIPCodeID = ZCM.ZIPCodeID LEFT OUTER JOIN      
                         dbo.CityMaster AS CityM WITH (NOLOCK) ON ZCM.CityID = CityM.CityID LEFT OUTER JOIN      
                         dbo.StateMaster AS SM WITH (NOLOCK) ON CityM.StateID = SM.StateID LEFT OUTER JOIN      
                         dbo.CountryMaster AS COM WITH (NOLOCK) ON COM.CountryID = SM.CountryID  LEFT JOIN      
                         [dbo].UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID

GO

