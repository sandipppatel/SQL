
CREATE PROCEDURE  [dbo].[Usp_IU_HiringManagerTrainingData]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date: 10 Jun 2021
-- Description:	To insert trinaing data for HM
-- EXEC Usp_IU_HiringManagerTrainingData 0, 0, 1, '2021-06-30 10:10', '2021-06-30 10:10', 'Larry', '', 2186, 2186, 0
-- EXEC Usp_IU_HiringManagerTrainingData 0,0,2,'2021-09-24','2021-09-16','Larry','',4998,4998,0    
-- Revised By: Vaibhavi Raval on 17 Nov 2022 - CAB 8561 - Slide#10 changes
-- =============================================
-- Add the parameters for the stored procedure here
@HiringManagerTrainingTxnID INT = 0,
@ClientHiringManagerID INT = 0,
@TrainingTypeMasterID INT = 0,
@ConductedDate DATETIME = NULL,
@CompletedDate DATETIME = NULL,
@TrainingConductedBy VARCHAR(100) = NULL,
@Comments VARCHAR(MAX) = NULL,
@CreatedOrModifiedBy INT = 0,
@CommunityMemberId AS INT = 0,
@IsVideoTraining AS BIT = 0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	BEGIN TRY
		DECLARE @ID INT = 0;

		IF (@CommunityMemberId > 0)
		BEGIN
			SET @ClientHiringManagerID = (SELECT TOP 1
					CHMM.ClientHiringManagerID
				FROM CommunityMemberMaster CMM WITH (NOLOCK)
				INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK)
					ON CMM.Email = CHMM.Email
				WHERE CMM.CommunityMemberID = @CommunityMemberId);
		END;

		IF @ConductedDate IS NULL OR @ConductedDate = ''
		BEGIN
			SET @CompletedDate = NULL
		END

		IF @ClientHiringManagerID > 0
			AND NOT EXISTS (SELECT
					1
				FROM HiringManagerTrainingTxn WITH (NOLOCK)
				WHERE ClientHiringManagerID = @ClientHiringManagerID
				AND TrainingTypeMasterID = @TrainingTypeMasterID)
		BEGIN
			INSERT INTO HiringManagerTrainingTxn (ClientHiringManagerID,
			TrainingTypeMasterID,
			ConductedDate,
			CompletedDate,
			HasCompleted,
			TrainingConductedBy,
			Comments,
			CreatedDate,
			CreatedBy,
			IsVideoTraining)
				VALUES (@ClientHiringManagerID, @TrainingTypeMasterID, @ConductedDate, @CompletedDate, CASE WHEN @CompletedDate IS NOT NULL AND @CompletedDate <> '' THEN 1 ELSE 0 END, @TrainingConductedBy, @Comments, GETDATE(), @CreatedOrModifiedBy, @IsVideoTraining)
			SET @ID = (SELECT TOP 1
					HiringManagerTrainingTxnID
				FROM HiringManagerTrainingTxn WITH (NOLOCK)
				WHERE ClientHiringManagerID = @ClientHiringManagerID
				AND TrainingTypeMasterID = @TrainingTypeMasterID)
		END
		ELSE
		BEGIN
			UPDATE HiringManagerTrainingTxn
			SET ConductedDate = @ConductedDate
			   ,CompletedDate = @CompletedDate
			   ,HasCompleted = (CASE
					WHEN @CompletedDate IS NOT NULL AND
						@CompletedDate <> '' THEN 1
					ELSE 0
				END)
			   ,TrainingConductedBy = @TrainingConductedBy
			   ,Comments = @Comments
			   ,ModifiedDate = GETDATE()
			   ,ModifiedBy = @CreatedOrModifiedBy
			WHERE ClientHiringManagerID = @ClientHiringManagerID			
			AND TrainingTypeMasterID = @TrainingTypeMasterID
			AND ((@HiringManagerTrainingTxnID > 0 AND HiringManagerTrainingTxnID = @HiringManagerTrainingTxnID) OR (@HiringManagerTrainingTxnID = 0 AND 1 = 1)) 

			IF(@HiringManagerTrainingTxnID > 0)
			BEGIN
				SET @ID = @HiringManagerTrainingTxnID
			END;
			ELSE
			BEGIN
				SET @ID = (SELECT
					TOP 1 HiringManagerTrainingTxnID
				FROM HiringManagerTrainingTxn WITH (NOLOCK)
				WHERE ClientHiringManagerID = @ClientHiringManagerID
				AND TrainingTypeMasterID = @TrainingTypeMasterID)
			END;
			
		END
		SELECT
			@ID
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT
			0
	END CATCH

	SET NOCOUNT OFF;
END

GO

