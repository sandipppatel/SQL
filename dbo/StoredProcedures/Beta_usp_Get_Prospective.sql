CREATE PROCEDURE [Beta_usp_Get_Prospective]   
/*  
Author  : Haresh Kyada  
Created ON. : 11/12/2018  
Description : Get prospective master data along with candidate back ground check and prospective vendor  
Parameter : exec [Beta_usp_Get_ProspectiveMaster] 1,0,10934040  
     --Will provide you param soon     

Srno.		Updated By					Update On				Description
1.			Brijesh						04-Desc-2024			Replaced Beta_vw_Candidate_All_Detail with [dbo].[vw_CandidateBasicDetail] (To resolve prospective details page slow loading issue)
*/  

@CompanyID TINYINT=0  
,@ProspectiveID INT = 0  
,@SelectionID INT=0  
AS  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
  IF(@ProspectiveID <> 0)  
     
   BEGIN  
    SELECT distinct pm.ProspectiveID,  
      pm.ContractTypeID,  
      pm.ProspectiveDistanceInMiles,  
      pm.Amount,        
      pm.PayRateID ,  
      pm.[Availability],  
      pm.Comments,        
      pVen.VendorID AS [VendorID]  
      ,S.CandidateID  
      ,S.RequirementID  
      ,S.SelectionID  
      ,ActionID=MS.ActionTaken  
      ,UserID=MS.UserID  
      ,RM.ClientID  
      ,CM.CandidateName  
      ,jt.JobTypeID  
    FROM [dbo].ProspectiveMaster pm WITH (NOLOCK)  
     LEFT OUTER JOIN [dbo].ProspectiveTXN ptxn WITH (NOLOCK) ON pm.ProspectiveID = ptxn.ProspectiveID  
     INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=ptxn.MultipleSelectionID  
     INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID  
     INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID  
     INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID  
     LEFT OUTER JOIN [dbo].ProspectiveVendor pVen WITH (NOLOCK) ON pm.ProspectiveID = pVen.ProspectiveID       
     LEFT OUTER JOIN [dbo].VendorMaster vm WITH (NOLOCK) ON pVen.VendorID = vm.VendorID  
     LEFT OUTER JOIN JobTypeMaster jt WITH (NOLOCK) ON RM.JobTypeID=jt.JobTypeID  
    WHERE pm.ProspectiveID = @ProspectiveID AND pm.CompanyID=@CompanyID     
      
   END   
  ELSE  
   BEGIN  
    SELECT S.CandidateID  
     ,S.RequirementID  
     ,S.SelectionID  
     ,Amount=RRate.PayRateToCandidate  
     ,PayRateID=RRate.PayRateTypeID  
     ,RM.ClientID  
     ,CM.CandidateName  
     ,JT.JobTypeID  
    FROM Selection S  WITH (NOLOCK)   
     INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID  
     LEFT JOIN RequirementRate RRate WITH (NOLOCK) ON RRate.RequirementID=RM.RequirementID  
     INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID  
        LEFT JOIN JobTypeMaster JT ON  RM.JobTypeID=JT.JobTypeID  
        WHERE S.SelectionID= @SelectionID  
     AND S.CompanyID=@CompanyID  
      
   END  
  
 SET NOCOUNT OFF   
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

