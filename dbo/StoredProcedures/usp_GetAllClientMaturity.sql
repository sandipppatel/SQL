


CREATE PROCEDURE [usp_GetAllClientMaturity]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 10-12-2016
-- Description	: Get All Employee Hire List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT       ClientMaturityID, MaturityText
	FROM         ClientMaturity
	order by ClientMaturityID asc
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

