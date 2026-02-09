
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_ContractDocument]
-- =============================================
-- Author:		Ravisha Joshi
-- Create date:	11-Aug-2023
-- Description:	to get document  for associated employer for this company(supplier)
-- =============================================
-- Add the parameters for the stored procedure here
/*
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.                        UpdatedDate                    UpdatedBy                     Description
1.
*/
@ClientReferralDocumentID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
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
             WHERE ClientReferralDocumentID = @ClientReferralDocumentID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT ON;
     END;

GO

