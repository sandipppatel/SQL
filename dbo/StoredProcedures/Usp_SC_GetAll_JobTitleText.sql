
CREATE PROCEDURE Usp_SC_GetAll_JobTitleText
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 18-11-2025
-- Description:	Get All Job Title Text
-- EXEC Usp_SC_GetAll_JobTitleText
-- =============================================
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
	JobTitleText AS Text 
		FROM JobTitleMaster WITH(NOLOCK)
		GROUP BY JobTitleText HAVING COUNT(0)>1;
END

GO

