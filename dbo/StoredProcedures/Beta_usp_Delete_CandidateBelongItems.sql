CREATE PROCEDURE [Beta_usp_Delete_CandidateBelongItems] 
--==================================================
	--Author		:	Haresh Kyada
	--Created ON.	:	04/21/2021	
--==================================================
 @ItemsID int=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
			DELETE FROM CandidateBelongItems 
			WHERE ItemsID=@ItemsID			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

