
CREATE PROCEDURE[dbo].[Usp_SC_Insert_IndicatorScoreInstance]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	11/26/2021
-- Description:	To insert indicator score instance from sourceconnect
-- =============================================
/*
Chnage History 
No.     Name               Date               Description
1      Sunil Jadhav      19 Jan 2026    Added Chcek for @JobTitle for Not Null Constraint in table IndicatorScoreInstance
*/
-- Add the parameters for the stored procedure here
@JobTitle VARCHAR(100)  = NULL,
@JobDescription VARCHAR(2000) = NULL,
@ZipCode VARCHAR(20)  = NULL
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    BEGIN TRY
        BEGIN TRANSACTION;
IF @JobTitle IS NOT NULL AND @JobTitle <>''
BEGIN 
        INSERT INTO IndicatorScoreInstance(JobTitle,JobDescription,ZipCode,CreatedDate)
        VALUES
        (@JobTitle,
        @JobDescription,
        @ZipCode,
        GETDATE()            
        );
        COMMIT TRANSACTION;
        SELECT IDENT_CURRENT('IndicatorScoreInstance');
 END

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

