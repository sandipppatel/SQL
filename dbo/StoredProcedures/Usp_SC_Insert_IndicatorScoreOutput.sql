
CREATE PROCEDURE[Usp_SC_Insert_IndicatorScoreOutput]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	11/26/2021
-- Description:	To insert indicator score instance from sourceconnect
-- EXEC command	: Exec [Usp_SC_Insert_IndicatorScoreOutput] 1,30,90
-- =============================================
-- Add the parameters for the stored procedure here
@IndicatorScoreInstanceID AS INT = NULL,
@JAIScore decimal(9,2) = NULL,
@LAIScore decimal(9,2)  = NULL
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO IndicatorScoreOutput(IndicatorScoreInstanceID,JAIScore,LAIScore)
        VALUES
        (@IndicatorScoreInstanceID,
        @JAIScore,
        @LAIScore             
        );
        COMMIT TRANSACTION;
        SELECT IDENT_CURRENT('IndicatorScoreOutput');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

