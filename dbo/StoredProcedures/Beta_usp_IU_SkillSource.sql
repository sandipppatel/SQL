CREATE PROCEDURE [Beta_usp_IU_SkillSource]
-- =============================================
-- Author :KRUTI TUR
-- Create date	: 09/12/2022
-- Description	: Insert or update SkillSource for individual 
/*
	Parameters	: Exec [Beta_usp_IU_SkillSource] 1,''
*/
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================
	@SkillSourceID INT = 0
	,@ProcessedSkill VARCHAR(1000) = NULL
	,@CreatedBy INT = 0
	,@Source VARCHAR(150) = NULL


AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ProcessedSkill <> ''
				AND @ProcessedSkill IS NOT NULL
				)
		BEGIN
		if (@SkillSourceID = 0 )
		begin 
			IF (
					NOT EXISTS (
						SELECT 1
						FROM [SkillSource] WITH (NOLOCK)
						WHERE ProcessedSkill = @ProcessedSkill and (ISDeleted <> 1 or ISDeleted is null or ISDeleted =0)
						)
					)
			BEGIN
				INSERT INTO [SkillSource] (Skills,ProcessedSkill,CreatedBy,CreatedDate,Source,ISDeleted)
				VALUES (@ProcessedSkill,@ProcessedSkill,@CreatedBy,GETDATE(),@Source,0 )

				SET @ID = IDENT_CURRENT('SkillSource')
			END
			else begin

			SET @ID = 1

			end 

			end 
			ELSE
			BEGIN
				UPDATE [SkillSource]
					SET ProcessedSkill = @ProcessedSkill,ModifiedBy = @CreatedBy,ModifiedDate = GETDATE()

				WHERE SkillSourceID = @SkillSourceID

				SET @ID = @SkillSourceID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0 ;
	END CATCH;
END

GO

