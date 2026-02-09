CREATE PROCEDURE [Beta_usp_Get_CareerBuilderAccountMaster]
-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 07-09-2023
	-- Description	: Get Single Record of dbo.CareerBuilderAccountMaster
	-- Parameters	: Exec [Beta_usp_Get_CareerBuilderAccountMaster] 
-- =============================================
 -- Parameters for CareerBuilderAccountMaster Table
 @CareerBuilderAccountID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
		CareerBuilderAccountID
      ,UserEmail
      ,Password
      ,IsActive
      ,CreatedBy
      ,CreatedDate
      ,ModifiedBy
      ,ModifiedDate
  FROM dbo.CareerBuilderAccountMaster WITH(NOLOCK)
  WHERE CareerBuilderAccountID=@CareerBuilderAccountID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

