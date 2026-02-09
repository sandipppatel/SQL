CREATE VIEW [dbo].[VW_ActiveHeadCount]    
/*    
 Desc : 7 = ActionTaken & 7 = HiringStatusID  --> means Active head count consider.    
*/    
as    
SELECT RM.ClientID, S.RequirementID, S.CandidateId, s.SelectionID, Ms.MultipleSelectionID,    
    CAST(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) as DATE) as ActionTakenDate, 7 ActionTaken, 7 HiringStatusID,    
  Assesment.UserID as AssesmentByUserID, MS.UserID as ActionTakenByUserID, Sub.UserId as SubmissionByUserID,    
  E.EmploymentStartDate as EmploymentStartDate, EEDate, EmploymentProjectStatusMasterID, rm.CompanyID    
FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID=CL.ClientID    
     INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1    
    INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3    
    OUTER APPLY(  
                         SELECT TOP 1 EmploymentOATXNID,      
                              EmploymentExpectedEndDate AS EEDate  
                              FROM EmploymentEnd e WITH(NOLOCK)  
                              WHERE  e.EmploymentOATXNID = EOATXN.EmploymentOATXNID   
                              ORDER BY ModifiedDate DESC  
                    )enddate 
    WHERE SS.ActionID=7 and MS.ActionTaken=7      
      and   CL.ClientID <> 110     
      and ((( rm.CompanyID  = 1 and CL.ClientAccountTypeID = 1 ))    
        OR (rm.CompanyID  = 14 and 1 = 1 ))      
      AND  OAM.HiringStatusID = 2      
      --and  ((( rm.CompanyID  = 1 and EmploymentProjectStatusMasterID in (1,10,11) ))    
      --  OR (rm.CompanyID  = 14 and EmploymentProjectStatusMasterID in (1,16)))   

GO

