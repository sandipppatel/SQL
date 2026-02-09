

CREATE PROCEDURE [dbo].[Usp_SC_IU_Selection]
--=============================================
--	Author		: Haresh Kyada
--	Created On	: 17 AUG 2022
--	Description	: [Usp_SC_IU_Selection]
--=============================================
@SelectionID int = 0
,@CandidateID INT = 0
,@PriorityID INT = 2 --medium	
,@RequirementID INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
			IF(NOT EXISTS (SELECT 1 FROM [dbo].Selection WITH(NOLOCK) WHERE CandidateID = @CandidateID AND RequirementID = @RequirementID))
				BEGIN
					IF(NOT EXISTS (SELECT 1 FROM [dbo].Selection WITH(NOLOCK) WHERE SelectionID = @SelectionID))
						BEGIN
							INSERT INTO [dbo].Selection
						(
							CandidateID,
							PriorityID,
							RequirementID,
							SelectionDate					
						)
						VALUES
						(
							@CandidateID,
							@PriorityID,
							@RequirementID,
							GETDATE()
						)
							SET @ID = IDENT_CURRENT('Selection')
						END
				END
			ELSE
				BEGIN
					SELECT @SelectionID=SelectionID FROM [dbo].Selection WITH(NOLOCK) WHERE CandidateID = @CandidateID AND RequirementID = @RequirementID
					UPDATE [dbo].Selection
						SET CandidateID = @CandidateID,
							PriorityID = @PriorityID,
							RequirementID = @RequirementID,
							SelectionDate = GETDATE()
						WHERE SelectionID = @SelectionID
					SET @ID = @SelectionID
				END

			SELECT @ID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		SELECT -1
		EXEC uspErrorHandling
	END CATCH;
END

GO

