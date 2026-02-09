
CREATE PROCEDURE [dbo].[usp_IU_WinAppUtility_Logs] 
/*
	-- Author : Brijesh
	-- Create date	: Dec/22/2022
	-- Description	:	saving windows utility logs

*/
@ClientID INT = 0,
@Type varchar(200) = NULL,
@Status1 BIT = 0,
@Status2 BIT = 1,
@Message varchar(2000) = NULL,
@Description varchar(2000) = NULL,
@UserID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		INSERT INTO WinAppUtilityLogs(ClientID,Type,Status1,Status2,Message,Description,CreatedBy,CreatedDate)
		Values(@ClientID,@Type,@Status1,@Status2, @Message,@Description,@UserID,GETDATE())

    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
		EXEC uspErrorHandling
  END CATCH;
END

GO

