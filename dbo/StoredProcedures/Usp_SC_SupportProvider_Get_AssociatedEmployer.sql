
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_AssociatedEmployer] 
-- =============================================    
-- Author:  Shilpa Kulkarni  
-- Create date: 11-Aug-2024   
-- Description: to get employers who is referred by this company(supplier)    
-- =============================================    
  
@ClientReferralTxnId INT = 0    
AS    
     BEGIN    
         -- SET NOCOUNT ON added to prevent extra result sets from    
         -- interfering with SELECT statements.    
         SET NOCOUNT ON;    
    
         -- Insert statements for procedure here    
         BEGIN TRY    
             SELECT CRT.ClientReferralTxnId,    
                    C.ClientName,    
                    C.ClientID,    
     CRST.AssociatedEmployerStatusMasterID AS ApprovalStatusID,    
     AESM.StatusText AS ApprovalStatus,    
     CRT.IsActive,    
     CRT.UserID AS CompanyUserID,    
	 CRT.UserID,
     UM.DisplayUserName AS CompanyUserName,    
     UM.JobTitleID,    
     JBM.JobTitleText,    
     UM.UserEmail AS Email,    
     CRST.Comments    
             FROM ClientMaster C WITH (NOLOCK)    
                  INNER JOIN ClientReferralTxn CRT WITH (NOLOCK) ON C.ClientID = CRT.ClientID    
                  LEFT JOIN SupportProviderMaster CM WITH (NOLOCK) ON CM.SupportProviderID = CRT.ReferredByCompanyID    
                  LEFT JOIN ClientReferralStatusTxn CRST WITH (NOLOCK) ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId          
                  LEFT JOIN AssociatedEmployerStatusMaster AESM WITH (NOLOCK) ON AESM.AssociatedEmployerStatusMasterID = CRST.AssociatedEmployerStatusMasterID          
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.SupportProviderID = CM.SupportProviderID AND UM.UserID = CRT.UserID    
                  LEFT JOIN JobTitleMaster JBM WITH (NOLOCK) ON JBM.JobTitleID = UM.JobTitleID    
             WHERE CRT.ClientReferralTxnId = @ClientReferralTxnId;    
    
      SELECT ClientReferralDocumentID    
     ,ClientReferralTxnId    
     ,IsActive    
     ,CreatedBy    
     ,CreatedDate    
     ,ModifiedBy    
     ,ModifiedDate    
     ,FileName    
     ,FileContent    
     ,FileType    
     ,FileExtention    
             FROM ClientReferralDocumentTxn C WITH (NOLOCK)                      
             WHERE ClientReferralTxnId = @ClientReferralTxnId and IsActive = 1;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
         SET NOCOUNT ON;    
     END;

GO

