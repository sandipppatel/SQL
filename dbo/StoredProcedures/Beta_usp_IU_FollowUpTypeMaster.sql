

CREATE PROCEDURE [Beta_usp_IU_FollowUpTypeMaster]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06-09-2017
-- Description	: Insert or update FollowUpTypeMaster  
-- =============================================
 @FollowUpTypeID INT=0
,@FollowUpTypeText VARCHAR(50)= NULL
,@FollowUpStageID INT=0
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@FollowUpTypeText<>'' and @FollowUpTypeText is not null)
		BEGIN
			IF (@FollowUpTypeID =0 or NOT EXISTS (SELECT 1 FROM FollowUpTypeMaster WITH(NOLOCK)
				WHERE FollowUpTypeID = @FollowUpTypeID ))
			BEGIN
				INSERT INTO [dbo].FollowUpTypeMaster (
					FollowUpTypeText
					,FollowUpStageID
					,CompanyID
					)
				VALUES (
					RTRIM(LTRIM(@FollowUpTypeText))
					,@FollowUpStageID
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('FollowUpTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].FollowUpTypeMaster
				SET FollowUpTypeText = RTRIM(LTRIM(@FollowUpTypeText))
					,FollowUpStageID=@FollowUpStageID
					,CompanyID=@CompanyID
				WHERE FollowUpTypeID = @FollowUpTypeID

				SET @ID = @FollowUpTypeID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

