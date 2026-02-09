
CREATE PROCEDURE  [Usp_SC_GetAll_DD_SkillLevelMaster]
-- =============================================
-- Author		: Suchit Khunt
-- Create date	: 21-01-2016
-- Description	: Get All Record of dbo.SkillLevelMaster
--Parameters	: Exec [Usp_SC_GetAll_DD_SkillLevelMaster] 
-- ============================================= 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT CAST(SkillLevelID AS NVARCHAR(MAX)) AS value
			,SkillLevelName AS text
		FROM SkillLevelMaster WITH (NOLOCK);
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

