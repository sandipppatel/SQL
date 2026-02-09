
CREATE PROCEDURE [Beta_usp_U_RequestTypeControl]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Insert or update RequestTypeControl for individual 
-- Parameters	: Exec [Usp_U_RequestTypeControl] 1,N'Assessment',N'Assessment',1
-- =============================================
@RequestTypeControlID INT  = 0
,@CompanyID tinyint=0
AS
BEGIN
	BEGIN TRY
         UPDATE [RequestTypeControl] SET 
				IsActive = 0   
			WHERE  CompanyID=@CompanyID AND RequestTypeControlID=@RequestTypeControlID

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
		SELECT 0;
	END CATCH;
END;

GO

