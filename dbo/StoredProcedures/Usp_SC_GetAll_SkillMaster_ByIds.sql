

CREATE PROCEDURE [Usp_SC_GetAll_SkillMaster_ByIds] 
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 06-10-2022
-- Description:	Get all skill master by id
-- EXEC Usp_SC_GetAll_SkillMaster_ByIds '39571'
-- =============================================
@SkillIds nvarchar(MAX) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT SkillID,
			SkillName
			FROM SkillMaster WITH(NOLOCK)
		 WHERE SkillID IN (SELECT Value FROM dbo.String_Split(@SkillIds, ','))
		 OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

