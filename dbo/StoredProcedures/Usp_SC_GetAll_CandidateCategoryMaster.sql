
CREATE PROCEDURE [Usp_SC_GetAll_CandidateCategoryMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 SEPT 2022
-- Description	: Get all Candidate Category Master
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY
		SELECT CandidateCategoryMasterID
            ,CandidateCategoryName
			,CandidateCategoryDescription
		FROM CandidateCategoryMaster WITH(NOLOCK)
		ORDER BY CandidateCategoryMasterID ASC
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

