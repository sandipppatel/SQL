
CREATE PROCEDURE [Usp_SC_GetAll_CommunityEventTypeMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02 JAN 2023
-- Description	: Get All event tuep
-- EXEC Usp_SC_GetAll_CommunityEventTypeMaster
-- =============================================
AS
BEGIN
	BEGIN TRY
		SELECT [Id] as value
		,[Name] as text
		FROM [dbo].[CommunityEventTypeMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
END

GO

