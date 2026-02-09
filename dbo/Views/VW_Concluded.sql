CREATE VIEW [dbo].[VW_Concluded]  
/*  
 Desc:  4 HiringStatusID -> Means Concluded  

 
----Updated By Haresh Kyada.  
----Date : 07-02-2025  
---- Comment ::The CompanyID should be static in the view, as per the SA migration requirements. The view should return records for both companies

----Update By Sandip Patel.
----Date: 09-aug-2025 
----Desc: Change code in Inner join to Left Join when Assessment did.  

-- */   

as  
 SELECT   
  RM.ClientID,   
  S.RequirementID,   
  S.CandidateId,   
  S.SelectionID,   
  MS.MultipleSelectionID,  
  CAST(ISNULL(enddate.EEDate, E.ModifiedDate) as DATE) as ActionTakenDate,   
  7 ActionTaken,   
  4 HiringStatusID,  
  Assesment.UserID as AssesmentByUserID,   
  MS.UserID as ActionTakenByUserID,   
  Sub.UserId as SubmissionByUserID,  
  EPSD.EmploymentProjectStatusMasterID,  
  EPSM.EmploymentProjectStatusText, -- Added by Nehal  
  EPSD.ProjectStatusComment, -- Added by Nehal  
  RM.RequirementCode, -- Added by Nehal  
  RM.JobTitleID, -- Added by Nehal  
  SS.ActionID as ForCurrentAction, -- Added by Nehal  
  HSM.HiringStatusText, -- Added by Nehal  
  CAST(E.EmploymentStartDate AS DATE) AS EmploymentStartDate, --Added By Sweta    
  CAST(OAM.OfferAcceptedStartDate as DATE) as OfferAcceptedStartDate -- Added By Sweta  
  ,sm1.StatusName
  ,RM.CompanyID
 FROM dbo.Selection AS S WITH (NOLOCK)  
  INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
   INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
  INNER JOIN dbo.HiringStatusMaster AS HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
  INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID  
  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
  LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSM.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID -- Added by Nehal  
  LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
  LEFT JOIN (     
     SELECT   
      EmploymentOATXNID,  
      EmploymentExpectedEndDate AS EEDate,  
      ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
     FROM EmploymentEnd WITH(NOLOCK)  
     ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND enddate.destrank = 1   
        LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID AND Assesment.ActionTaken = 1  
        INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID AND Sub.ActionTaken = 3  
        LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
        LEFT OUTER JOIN StatusMaster SM1 WITH (NOLOCK) ON SM1.StatusID = RST.StatusID  
 WHERE --EOATXN.CompanyID = 1  
     --AND EPSD.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7) -- commented by Nehal   
     --AND 
	 EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)  
     AND RM.ClientID <> 110

GO

