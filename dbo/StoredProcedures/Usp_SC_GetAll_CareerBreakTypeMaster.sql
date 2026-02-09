

CREATE PROCEDURE [Usp_SC_GetAll_CareerBreakTypeMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 SEPT 2022
-- Description	: Get all Career break type
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		SELECT CareerBreakTypeID
			,CareerBreakTypeText
			,CreatedDate
			,CompanyID
		FROM  CareerBreakTypeMaster  WITH(NOLOCK)				
		ORDER BY CareerBreakTypeText ASC
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

