
 CREATE PROCEDURE [Usp_GetAll_CompanyReferralClients]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	30-12-2019
-- Description:	to get employers list who are referred by this company(supplier)
-- =============================================
-- Add the parameters for the stored procedure here
/*
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.                        UpdatedDate                    UpdatedBy                     Description
1,                           10-Aug-2023					Ravisha                       CAB 9685 Added columns in select query
*/
@CompanyID INT = 0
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
					CRT.IsActive,
					CRST.Comments
             FROM ClientMaster C WITH (NOLOCK)
                  INNER JOIN ClientReferralTxn CRT WITH (NOLOCK) ON C.ClientID = CRT.ClientID
                  LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID = CRT.ReferredByCompanyID
                  LEFT JOIN ClientReferralStatusTxn CRST WITH (NOLOCK) ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId				  
                  LEFT JOIN AssociatedEmployerStatusMaster AESM WITH (NOLOCK) ON AESM.AssociatedEmployerStatusMasterID = CRST.AssociatedEmployerStatusMasterID				  
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.CompanyID = CM.CompanyID AND UM.UserID = CRT.CreatedBy
                  LEFT JOIN UserMaster UMCr WITH (NOLOCK) ON UMCr.UserID = CRT.CreatedBy
                  LEFT JOIN UserMaster UMAp WITH (NOLOCK) ON UMAp.UserID = ISNULL(CRST.ModifiedBy,CRST.CreatedBy)
             WHERE ReferredByCompanyID = @CompanyID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT ON;
     END;

GO

