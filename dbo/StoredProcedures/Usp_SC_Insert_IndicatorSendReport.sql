
CREATE PROCEDURE[Usp_SC_Insert_IndicatorSendReport]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	11/26/2021
-- Description:	To insert indicator report from sourceconnect
-- EXEC command	: Exec [Usp_SC_Insert_IndicatorSendReport] 'Joy Shah','test@rangam.com','9856112230',true,1
-- =============================================
-- Add the parameters for the stored procedure here
@Name VARCHAR(100)  = NULL,
@Email VARCHAR(255) = NULL,
@Phone VARCHAR(20)  = NULL,
@IsRegister BIT  = NULL,
@IndicatorScoreOutputID AS INT  = NULL 
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
	DECLARE @ID INT = NULL;
	
    -- Insert statements for procedure here
    BEGIN TRY
		SET @ID = (SELECT IndicatorSendReportID FROM IndicatorSendReport where Email = @Email);

		IF (@ID IS NULL)
		BEGIN
			BEGIN TRANSACTION;
			INSERT INTO IndicatorSendReport(Name,Email,Phone,IsRegister)
			VALUES
			(@Name,
			@Email,
			@Phone,
			@IsRegister          
			);
			COMMIT TRANSACTION;
			SET @ID = IDENT_CURRENT('IndicatorSendReport');
		END;
		
		BEGIN TRANSACTION;
			INSERT INTO IndicatorScoreTxn(IndicatorScoreOutputID,IndicatorSendReportID,SendReportDate)
			VALUES
			(@IndicatorScoreOutputID,
			@ID,				
			GETDATE()            
			);
		COMMIT TRANSACTION;
		SELECT IDENT_CURRENT('IndicatorScoreTxn');		
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

