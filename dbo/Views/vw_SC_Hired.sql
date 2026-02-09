CREATE VIEW [dbo].[vw_SC_Hired]  
  
AS  
SELECT DISTINCT  
                    MS.MultipleSelectionID,  
					S.SelectionID,
                    CMs.ClientName,  
                    ISNULL(cct.ClientContactName, '--') AS VendorManager,  
                    ISNULL(cct.ContactNumber, '') AS ContactNumber,  
                    RM.RequirementCode,  
                    RM.RequirementID,  
                    JTM.JobTitleText,  
                    CM.CandidateID,  
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,  
                    CM.Email,  
                    CM.Home,  
                    CM.Mobile,  
                    CM.Fax,  
                    CM.Work,  
                    CM.WorkExt,  
                    ActionTakenDate = ms.ActionTakenDate,  
                    AM.ActionName AS CurrentAction,  
                    SubmissionStatus = HSM.HiringStatusText,  
                    ActM.DisplayUserName AS AccountManager,  
                    EPSD.ProjectStatusComment,  
                    EPSM.EmploymentProjectStatusText,  
                    RLoc.BaseAddress AS RequirementLocation,  
                    CONVERT(VARCHAR(15),EPSD.AnticipatedDate,101) AS AnticipatedDate,  
                    RM.ClientJobCode,  
                    HiringManagers = STUFF(  
                                          (  
                                              SELECT CONCAT('; ', CHMM.ClientHiringManagerName)  
                                              FROM [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK)  
                                                   INNER JOIN [dbo].RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID  
                                              WHERE RM.RequirementID = RHMT.RequirementID  
                                              FOR XML PATH('')  
                                          ), 1, 1, ''),  
                    HiringManagerLocations = STUFF(  
                                                  (  
                                                      SELECT CASE  
                                                                 WHEN EXISTS  
                                                      (  
                                                          SELECT 1  
                                                          FROM [dbo].ClientHiringManagerMaster aCHMM WITH (NOLOCK)  
                                                               LEFT JOIN [dbo].ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID  
                                                               LEFT JOIN [dbo].vw_SC_AddressDetail aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID                                                                 
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID  
                                                      )  
                                                                 THEN '; '+  
                                                      (  
                                                          SELECT ISNULL(NULLIF(CONCAT(CHCM.CityName, ' ', NULLIF(CONCAT(CHCM.StateShortName, ''), '')), ' '), '--')  
                                                          FROM [dbo].ClientHiringManagerMaster aCHMM WITH (NOLOCK)  
                                                               LEFT JOIN [dbo].ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID  
                                                               LEFT JOIN [dbo].vw_SC_AddressDetail CHCM WITH (NOLOCK) ON CHCM.AddressID = aCHMCT.AddressID  
                                                          WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID  
                                                      )  
                                                 ELSE CONCAT('; ', '--')  
                                                             END  
                                                      FROM [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK)  
                                                           INNER JOIN [dbo].RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID  
                                                           LEFT JOIN [dbo].ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID  
               LEFT JOIN [dbo].vw_SC_AddressDetail CHCM WITH (NOLOCK) ON CHCM.AddressID = CHMCT.AddressID  
                                                      WHERE RM.RequirementID = RHMT.RequirementID  
                                                      FOR XML PATH('')  
                                                  ), 1, 1, ''),  
                    HiringManagerDepartments = STUFF(  
                                                    (  
                                                        SELECT CASE  
                                                                   WHEN EXISTS  
                                                        (  
                                                            SELECT 1  
                                                            FROM [dbo].DepartmentMaster DM WITH (NOLOCK)  
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID  
                                                        )  
                                                                   THEN '; '+  
                                                        (  
                                                            SELECT DM.DepartmentName  
                                                            FROM [dbo].DepartmentMaster DM WITH (NOLOCK)  
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID  
                                                        )  
                                                                   ELSE CONCAT('; ', '--')  
                                                               END  
                                                        FROM [dbo].ClientHiringManagerMaster CHMM WITH (NOLOCK)  
                                                             INNER JOIN [dbo].RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID  
                                                        WHERE RM.RequirementID = RHMT.RequirementID  
                                                        FOR XML PATH('')  
                                                    ), 1, 1, '')  
                      
     ,RST.StatusID  
       
     ,enddate.EEDate  
     ,E.ModifiedDate  
     ,E.CreatedDate as EmpCreatedDate  
     ,OAM.OfferAcceptedEndDate  
     ,OAM.OfferAcceptedStartDate  
     ,EPSD.EmploymentProjectStatusMasterID  
     ,RM.CostCenterNumber  
     ,RM.DepartmentID  
     ,RLoc.StateID  
     ,RM.ClientID  
     ,SS.ActionID  
     ,ms.ActionTaken  
     ,oam.HiringStatusID  
     ,E.EmploymentStartDate  
     ,OAM.ContractTypeID  
     ,CM.EmployeeSID  
     ,TransferredTo.RequirementCode AS TransferredToRequirementCode  
     ,TransferredTo.CreatedDate AS TransferredReqDtlCreatedDate  
                    ,TransferredTo.RequirementID AS TransferredToRequirementID  
     ,SubmittedBy = SubUM.DisplayUserName  
     ,Location=CLoc.BaseAddress 
	 ,CM.CompanyID
	 ,RUT.ResourceCoordinator
	 ,RLoc.CityID
	 ,RLoc.AddressID
	 ,S.CompanyID AS 'SCompanyID'
	 ,SubUM.DisplayUserName
             FROM [dbo].MultipleSelection as MS WITH (NOLOCK)  
                  INNER JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID  
                  INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID  
      LEFT JOIN [dbo].MultipleSelection  subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3  
      LEFT JOIN [dbo].UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID                                      
                  INNER JOIN [dbo].OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN [dbo].OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
                  INNER JOIN [dbo].HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
                  INNER JOIN [dbo].CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID  
         INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                  INNER JOIN [dbo].RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                  INNER JOIN [dbo].JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
                  INNER JOIN [dbo].ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID  
                  LEFT OUTER JOIN [dbo].RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID  
                  LEFT OUTER JOIN [dbo].ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID  
                  INNER JOIN [dbo].ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID  
                  LEFT OUTER JOIN [dbo].RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID --LEFT JOIN  UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator  
                  LEFT OUTER JOIN [dbo].UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager  
                  INNER JOIN [dbo].UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
                  INNER JOIN [dbo].EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
                  LEFT OUTER JOIN [dbo].EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                  LEFT OUTER JOIN [dbo].Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID  
      LEFT OUTER JOIN  
      (  
     SELECT EmploymentOATXNID,  
                        EmploymentExpectedEndDate AS EEDate,  
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
      FROM [dbo].EmploymentEnd WITH(NOLOCK)  
      ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                    AND enddate.destrank = 1     
                  LEFT OUTER JOIN [dbo].EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID  
                    
    LEFT OUTER JOIN  
             (  
                 SELECT RM1.RequirementID,  
                        RM1.RequirementCode,  
                        S.CandidateID,  
                        TCT.CreatedDate  
                 FROM [dbo].TransferredCandidateTxn TCT WITH (NOLOCK)  
                      INNER JOIN [dbo].MultipleSelection MS1 WITH (NOLOCK) ON TCT.NewMultipleSelectionID = MS1.MultipleSelectionID  
                      INNER JOIN [dbo].Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID  
                      INNER JOIN [dbo].RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID  
             ) TransferredTo ON TransferredTo.CandidateID = S.CandidateID  
      
     LEFT JOIN [dbo].RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
     LEFT JOIN [dbo].vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID  
     LEFT JOIN [dbo].CandidateContactTxn AS CanLoc WITH (NOLOCK) ON CanLoc.CandidateID = CM.CandidateID  
     LEFT JOIN [dbo].vw_SC_AddressDetail CLoc WITH (NOLOCK) ON CLoc.AddressID = CanLoc.AddressID;

GO

