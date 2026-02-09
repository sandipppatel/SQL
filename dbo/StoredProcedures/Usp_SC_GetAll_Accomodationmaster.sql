

CREATE PROCEDURE [Usp_SC_GetAll_Accomodationmaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 SEPT 2022
-- Description	: Get all Accomodation master
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY
		SELECT AccomodationID
			,AccomodationText			
		FROM Accomodationmaster WITH(NOLOCK)
		ORDER BY AccomodationID ASC
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

