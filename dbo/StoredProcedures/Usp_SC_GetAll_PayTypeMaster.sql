
CREATE PROCEDURE [Usp_SC_GetAll_PayTypeMaster]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 05 SEPT 2022
-- Description: Get all Pay Type
-- select * from PayTypeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
		 PayTypeID
		 ,PayTypeText
		 ,CompanyID
  FROM [dbo].[PayTypeMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

