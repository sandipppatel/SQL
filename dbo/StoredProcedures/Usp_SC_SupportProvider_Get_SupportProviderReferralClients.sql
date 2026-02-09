
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_SupportProviderReferralClients]  
-- =============================================  
-- Author:  Shilpa Kulkarni
-- Create date: 15-Aug-2024  
-- Description: to get employers  who are referred by this company(supplier)  
-- =============================================  
@SupportProviderID INT = 0,  
@ClientID INT = 0  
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
                    CRT.ReferredByCompanyID,  
                    CRT.CreatedDate,  
                    CRT.CreatedBy,  
                    UM.DisplayUserName AS ReferredBy,  
     UMCr.DisplayUserName AS CreatedByName,  
     CASE WHEN CRST.AssociatedEmployerStatusMasterID = 3 THEN ''  
       ELSE UMAp.DisplayUserName END AS ApprovedByName,   
     ISNULL(CRST.ModifiedDate,CRST.CreatedDate) AS ApprovedDate,  
     CRST.AssociatedEmployerStatusMasterID AS ApprovalStatusID,  
     AESM.StatusText AS ApprovalStatus,  
     CRT.IsActive  
  
             FROM ClientMaster C WITH (NOLOCK)  
                  INNER JOIN ClientReferralTxn CRT WITH (NOLOCK) ON C.ClientID = CRT.ClientID  
                  LEFT JOIN SupportProviderMaster CM WITH (NOLOCK) ON CM.SupportProviderID = CRT.ReferredByCompanyID  
                  LEFT JOIN ClientReferralStatusTxn CRST WITH (NOLOCK) ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId        
                  LEFT JOIN AssociatedEmployerStatusMaster AESM WITH (NOLOCK) ON AESM.AssociatedEmployerStatusMasterID = CRST.AssociatedEmployerStatusMasterID        
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.SupportProviderID = CM.SupportProviderID AND UM.UserID = CRT.CreatedBy  
                  LEFT JOIN UserMaster UMCr WITH (NOLOCK) ON UMCr.UserID = CRT.CreatedBy  
                  LEFT JOIN UserMaster UMAp WITH (NOLOCK) ON UMAp.UserID = ISNULL(CRST.ModifiedBy,CRST.CreatedBy)  
             WHERE ReferredByCompanyID = @SupportProviderID AND c.ClientID = @ClientID;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT ON;  
     END;

GO

