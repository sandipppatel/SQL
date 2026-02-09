CREATE PROCEDURE [Beta_usp_IU_RequirementRemoteWork]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 12/22/2020
-- Description	: Insert or update RequirementRemoteWork for individual 
-- =============================================
	@RequirementID int=0
	,@IsStartRemoteDueToCovid BIT=0	
	,@UserID int=0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				NOT EXISTS (
					SELECT 1
					FROM RequirementRemoteWork WITH (NOLOCK)
					WHERE RequirementID = @RequirementID AND CompanyID=@CompanyID
					)
				)
			BEGIN
				INSERT INTO [dbo].RequirementRemoteWork (RequirementID,IsStartRemoteDueToCovid,CreateDate,CreatedBy,CompanyID)
				VALUES (@RequirementID,@IsStartRemoteDueToCovid,GETDATE(),@UserID,@CompanyID)
			END
		ELSE
			BEGIN
				UPDATE [dbo].RequirementRemoteWork
				SET IsStartRemoteDueToCovid =@IsStartRemoteDueToCovid
				WHERE CompanyID=@CompanyID AND RequirementID=@RequirementID 
				
			END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

