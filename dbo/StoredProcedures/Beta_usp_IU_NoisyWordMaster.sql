

CREATE PROCEDURE [Beta_usp_IU_NoisyWordMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19-04-2019
-- Description	: Insert or update NoisyWordMaster for individual 
-- Parameters	: Exec [Usp_IU_NoisyWordMaster] 1,N'bg check',1081
-- =============================================
 @NoisyWordID INT=0
,@NoisyWordText VARCHAR(250)
,@CreatedBy INT
,@CompanyID TINYINT  
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@NoisyWordText<>'' and @NoisyWordText is not null)
			BEGIN
				IF (@NoisyWordID =0 or NOT EXISTS (SELECT 1 FROM NoisyWordMaster WHERE NoisyWordID = @NoisyWordID))
					BEGIN
						INSERT INTO [dbo].NoisyWordMaster (
							NoisyWordText
							,CreatedBy
							,CreatedDate
							,CompanyID)
						VALUES (
							@NoisyWordText
							,@CreatedBy
							,GETDATE()
							,@CompanyID
							)

						SET @ID = IDENT_CURRENT('NoisyWordMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].NoisyWordMaster
						SET NoisyWordText= @NoisyWordText
							,CompanyID=@CompanyID
						WHERE NoisyWordID= @NoisyWordID

						SET @ID = @NoisyWordID
					END
			END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

