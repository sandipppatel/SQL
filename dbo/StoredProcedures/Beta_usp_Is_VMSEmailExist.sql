CREATE PROCEDURE [Beta_usp_Is_VMSEmailExist]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 16/DEC/2019
	-- Description	: get VMS Email for check remote validation
	-- Parameters	: Exec [Beta_usp_Is_VMSEmailExist]
	-- =============================================
	@ClientID INT=0
	,@ClientContactTxnID	INT = 0
	,@Email VARCHAR(250)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@ClientContactTxnID <> 0)
			BEGIN
				SELECT ClientContactTxnID FROM ClientContactTxn WITH(NOLOCK)
				WHERE ClientContactTxnID <> @ClientContactTxnID 
				AND UPPER(LTRIM(RTRIM(Email)))=UPPER(LTRIM(RTRIM(@Email))) 
				AND ClientID=@ClientID
			END
		ELSE
			BEGIN
				SELECT ClientContactTxnID FROM ClientContactTxn WITH(NOLOCK)
					WHERE UPPER(LTRIM(RTRIM(Email)))=UPPER(LTRIM(RTRIM(@Email)))
					AND ClientID=@ClientID
			END
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

