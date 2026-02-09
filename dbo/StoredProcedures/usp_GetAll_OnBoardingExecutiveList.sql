CREATE PROCEDURE [usp_GetAll_OnBoardingExecutiveList]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 07-SEP-2018
-- Description	: Get All  OnBoarding Executive List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT UserID,DisplayUserName
		FROM UserMaster With(NOLOCK)
		WHERE USERID IN(1365,1429,1132,1408,301,1337,1398,1364)
		Order by DisplayUserName ASC

	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

