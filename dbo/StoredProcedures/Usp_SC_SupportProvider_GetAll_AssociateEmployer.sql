
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_AssociateEmployer]      
-- =============================================      
-- Author:  Shilpa Kulkarni    
-- Create date: 06 AUG 2024      
-- Description: Get all Employer Associate with Support Provider      
-- EXEC [Usp_SC_SupportProvider_GetAll_AssociateEmployer]     4572 ,1,10  
  
-- =============================================      
      
@SupportProviderID INT=0      
,@PageNo INT = 1      
,@PageSize INT=10      
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;      
  BEGIN         
   IF(@PageSize = 0)      
                 BEGIN      
                     SET @PageSize = 20      
                 END;      
             DECLARE @firstRecord INT;      
             SET @firstRecord = (@pageNo - 1) * @pageSize;      
      
      
   SELECT       
    TotalCount=COUNT(0) OVER()      
    ,CRT.ClientReferralTxnId      
                ,CM.ClientName      
                ,CM.ClientID      
                ,CRT.ReferredByCompanyID      
                ,CRT.CreatedDate      
                ,ReferredBy=UM.DisplayUserName      
    ,CreatedBy=UMCr.DisplayUserName      
    ,ApprovedBy=CASE WHEN CRST.AssociatedEmployerStatusMasterID = 3 THEN ''      
      ELSE UMAp.DisplayUserName END        
    ,ApprovedDate=ISNULL(CRST.ModifiedDate,CRST.CreatedDate)       
    ,CRST.AssociatedEmployerStatusMasterID
	--=CASE WHEN CRT.IsActive=0 THEN        
 --     0       
 --    ELSE       
 --     CRST.AssociatedEmployerStatusMasterID       
 --    END      
    ,AESM.StatusText
	--=CASE WHEN CRT.IsActive=0 THEN  'Deactivated'       
 --    WHEN CRST.AssociatedEmployerStatusMasterID=3 then 'Pending Approval'      
 --    ELSE AESM.StatusText  END      
    ,CRT.IsActive      
    ,CRST.Comments      
    ,ViewCredential.CredentialCount      
   FROM ClientReferralTxn CRT WITH(NOLOCK)      
   INNER JOIN ClientMaster CM WITH(NOLOCK)      
    ON CM.ClientID=CRT.ClientID         
   LEFT JOIN CompanyMaster Company WITH (NOLOCK)       
    ON Company.CompanyID = CRT.ReferredByCompanyID      
            LEFT JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)       
    ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId            
            LEFT JOIN AssociatedEmployerStatusMaster AESM WITH (NOLOCK)       
    ON AESM.AssociatedEmployerStatusMasterID = CRST.AssociatedEmployerStatusMasterID            
            LEFT JOIN UserMaster UM WITH (NOLOCK)       
    ON UM.CompanyID = CM.CompanyID AND UM.UserID = CRT.CreatedBy      
            LEFT JOIN UserMaster UMCr WITH (NOLOCK)       
    ON UMCr.UserID = CRT.CreatedBy      
            LEFT JOIN UserMaster UMAp WITH (NOLOCK)       
    ON UMAp.UserID = ISNULL(CRST.ModifiedBy,CRST.CreatedBy)      
   LEFT JOIN(SELECT ClientReferralTxnId,COUNT(0) CredentialCount FROM ClientReferralDocumentTxn CDT WITH(NOLOCK)      
    GROUP BY ClientReferralTxnId      
    )ViewCredential ON ViewCredential.ClientReferralTxnId=CRT.ClientReferralTxnId      
   WHERE CRT.ReferredByCompanyID=@SupportProviderID       
   ORDER BY CM.ClientName ASC      
   OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY      
            OPTION(RECOMPILE);      
  END      
       
   SET NOCOUNT OFF;      
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
    END CATCH;      
END

GO

