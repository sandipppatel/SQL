
CREATE PROCEDURE [Usp_SC_GetAll_JobSearchPriorityMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 SEPT 2022
-- Description	: Get all JobSearch Priority Master
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY
		SELECT JobSearchPriorityID
			,JobSearchPriorityText			
		FROM JobSearchPriorityMaster WITH (NOLOCK)
		ORDER BY JobSearchPriorityID ASC
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

