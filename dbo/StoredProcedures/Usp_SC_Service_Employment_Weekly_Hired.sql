

CREATE PROCEDURE [Usp_SC_Service_Employment_Weekly_Hired]      
/*      
 -- =============================================      
  Author  : Shailesh Desai     
  Updated On : 08/04/2025      
  Description : Summary of Candidate hired within a week.       
  Parameters : Exec [Usp_SC_Service_Employment_Weekly_Hired]      
 -- =============================================      
*/      
AS      
BEGIN      
 BEGIN TRY      
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON;      
      
  SELECT  S.SelectionID,    
     CM.CandidateID,    
     RM.RequirementID,    
     CL.ClientName,    
     ISNULL(nullif(CONCAT (CM.FirstName,' ',NULLIF(CONCAT (CM.LastName,' '), ' ')), ''), CM.Email) AS EmployeeName,    
     OAM.ContractTypeID,    
     CAST(E.EmploymentStartDate as DATE) as EmploymentStartDate,    
     EmploymentEndDate  = ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)      
     ,CASE WHEN ( DATEADD(DAY, 90, E.EmploymentStartDate)<=GETDATE()) THEN 'Yes' ELSE 'No' END AS IsEligibleHealthInsurance    
     ,ISNULL(convert(varchar(12),E.BillRate) +'/'+ PRM.PayRateTypeText,'') as 'BillRateFromClient'    
     ,ISNULL(convert(varchar(12),E.PayRate) +'/'+ PRM.PayRateTypeText,'') as 'PayRateToCandidate'     
     ,IsEligible401K= CASE WHEN (SELECT FlagID AS EEDate FROM CandidateFlag CF WITH(NOLOCK) WHERE cf.FlagID=6 AND cf.CandidateID=cm.CandidateID ) IS NOT NULL THEN 'Yes' ELSE 'No' END     
     ,STM.StateName    
     ,CRTM.ContractTypeText    
     ,ExemptStatus = ISNULL((SELECT TOP 1  CASE WHEN IsExempt = 1 THEN 'Exempt' ELSE 'Non-exempt' END    
        FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = EOTxn.EmploymentOATXNID),'--') -- Added by Shailesh for Exempt Status    
     FROM Selection S WITH(NOLOCK)    
     INNER JOIN SingleSelection SS WITH(NOLOCK)     on S.SelectionID=SS.SelectionID    
     INNER JOIN CandidateMaster CM WITH(NOLOCK)     on CM.CandidateID=S.CandidateID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK)     on S.RequirementID=RM.RequirementID    
     INNER JOIN ClientMaster CL WITH(NOLOCK)       on RM.ClientID=CL.ClientID    
     INNER JOIN MultipleSelection MS WITH(NOLOCK)     on MS.SelectionID=S.SelectionID    
     INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)     on OAT.MultipleSelectionID=MS.MultipleSelectionID    
     INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)     on OAM.OfferAcceptedID=OAT.OfferAcceptedID    
     INNER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)     on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID    
     INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)     on HSM.HiringStatusID=OAM.HiringStatusID    
     INNER JOIN ContractTypeMaster CRTM WITH(NOLOCK)     on CRTM.ContractTypeID = OAM.ContractTypeID    
     INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)     ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
     LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)     on CCTX.CandidateID=CM.CandidateID --Change made by Nehal         
     INNER JOIN AddressMaster AM WITH (NOLOCK)      ON AM.AddressID = CCTX.AddressID    
     INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)      ON ZCM.ZIPCodeID = AM.ZIPCodeID    
     INNER JOIN CityMaster CTM WITH (NOLOCK)      ON CTM.CityID = ZCM.CityID    
     INNER JOIN StateMaster STM WITH (NOLOCK)      ON STM.StateID = CTM.StateID    
     INNER JOIN Employment E WITH(NOLOCK)     on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID    
     INNER JOIN PayRateTypeMaster PRM WITH(NOLOCK)     ON  PRM.PayRateTypeID = E.PayRateTypeID    
     LEFT OUTER JOIN (    
       SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,    
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank    
        FROM EmploymentEnd      
     ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1         
     where SS.ActionID = 7 and MS.ActionTaken = 7      
      and  HSM.HiringStatusID = 2      
      --and EmploymentProjectStatusMasterID = 1     
      and CAST(E.EmploymentStartDate as DATE) BETWEEN CAST(GETDATE()-7 as DATE) and CAST(GETDATE() AS DATE)    
 and S.CompanyID = 14  
     ORDER BY E.EmploymentStartDate       
      
   SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

