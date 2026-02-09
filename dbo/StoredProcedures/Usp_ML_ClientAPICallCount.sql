CREATE PROCEDURE [Usp_ML_ClientAPICallCount]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 11-30-2021
-- Description	: Deduct API Call Count . 
/*
	Parameters	:  
*/
-- =============================================
@ClientID	int					= 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			 UPDATE [dbo].[ClientAPIConfig] SET [APICallCount]  = [APICallCount]  - 1
					Where @ClientID = ClientID;


		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

