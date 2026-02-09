
CREATE PROCEDURE[dbo].[Usp_SC_IU_ClientDetails]
-- =============================================
-- Author		: Haresh Kyada		
-- Create date	: 04 NOV 2022
-- Description	: Insert/update client Mapping 
-- =============================================
@ClientID INT=0,
@SourceProsClientID INT=0,
@IsInterviewTrainningRequired VARCHAR(500)=NULL,
@CreatedOrModifiedBy INT=0

AS
    BEGIN         
		BEGIN TRY
	    SET NOCOUNT ON;
        
		DECLARE @ID INT=0

		--check entry in SourcePros
		EXEC SourcePros.[dbo].[usp_SC_IU_ClientAtsTxn] 0,@SourceProsClientID,@ClientID

		IF NOT EXISTS(SELECT 1 FROM ClientMappingWithSourcePros WITH(NOLOCK) WHERE SourceAbledClientID=@ClientID)
			BEGIN
				INSERT INTO ClientMappingWithSourcePros(SourceAbledClientID,SourceProsClientID)
				VALUES(@ClientID,@SourceProsClientID)
			END
		ELSE
			BEGIN
				UPDATE ClientMappingWithSourcePros SET SourceProsClientID=@SourceProsClientID
					,SourceAbledClientID=@ClientID
				WHERE SourceAbledClientID=@ClientID
			END

		DECLARE @TrainingTypeMasterID INT=1 --interview Trainning Type 
		IF(@IsInterviewTrainningRequired=1)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM ClientTrainingRequiredTxn WITH(NOLOCK) WHERE ClientID=@ClientID AND TrainingTypeMasterID=@TrainingTypeMasterID)
					BEGIN
						INSERT INTO ClientTrainingRequiredTxn(ClientID,TrainingTypeMasterID,CreatedDate,CreatedBy,IsActive)
						VALUES(@ClientID,@TrainingTypeMasterID,GETDATE(),@CreatedOrModifiedBy,1)
					END
				ELSE
					BEGIN
						UPDATE ClientTrainingRequiredTxn 
						SET IsActive=1,
							ModifiedDate=GETDATE(),
							ModifiedBy=@CreatedOrModifiedBy
						WHERE ClientID=@ClientID AND TrainingTypeMasterID=@TrainingTypeMasterID
					END
			END
		ELSE
			BEGIN
				UPDATE ClientTrainingRequiredTxn 
						SET IsActive=0,
							ModifiedDate=GETDATE(),
							ModifiedBy=@CreatedOrModifiedBy
						WHERE ClientID=@ClientID AND TrainingTypeMasterID=@TrainingTypeMasterID
			END

		SELECT @ClientID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling
	END CATCH
END;

GO

