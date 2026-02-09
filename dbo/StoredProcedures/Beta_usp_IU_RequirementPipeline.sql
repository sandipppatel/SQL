

CREATE PROCEDURE [Beta_usp_IU_RequirementPipeline]
	/*
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
Description :	Insert Requirement Pipeline 
				Task 1467			
Parameter	:	exec [Usp_IU_RequirementPipeline]
				@ActualRequirementID = 33543,
				@PipelinedRequirementID=33563,
				@IsActive=1,
				@CreatedOrModifiedBy=66
				
*/
	(
	@ActualRequirementID INT = 0
	,@PipelinedRequirementID INT = 0
	,@IsActive BIT = 1
	,@CreatedOrModifiedBy INT = 0
	,@CompanyID TINYINT=NULL
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @RequirementPipelineID INT = 0
		
		-- Insert Actual Requirement
		IF (@ActualRequirementID <> 0)
		BEGIN
			SELECT top 1 @RequirementPipelineID = RequirementPipelineID
			FROM RequirementPipeline WITH (NOLOCK)
			WHERE ActualRequirementID = @ActualRequirementID

			IF (@RequirementPipelineID = 0 or @RequirementPipelineID is null)
			BEGIN
				INSERT INTO [dbo].RequirementPipeline (ActualRequirementID,CompanyID )
				VALUES (@ActualRequirementID,@CompanyID )

				SET @RequirementPipelineID = IDENT_CURRENT('RequirementPipeline')
			END
		END

		--Get @RequirementPipelineID
		if(@RequirementPipelineID=0 
			and @PipelinedRequirementID <> 0)
			begin
				Select top 1 @RequirementPipelineID=RequirementPipelineID
					from RequirementPipelineTxn
				where PipelinedRequirementID=@PipelinedRequirementID 
			end

		-- Insert Pipelined Requirement
		IF (@PipelinedRequirementID <> 0
			AND @RequirementPipelineID <> 0
			AND @CreatedOrModifiedBy <> 0
			)
		BEGIN
			INSERT INTO [dbo].RequirementPipelineTxn (
				RequirementPipelineID
				,PipeLinedRequirementID
				,IsActive
				,CreatedBy
				,CompanyID 
				)
			VALUES (
				@RequirementPipelineID
				,@PipeLinedRequirementID
				,@IsActive
				,@CreatedOrModifiedBy
				,@CompanyID 
				)
				--SET @ID = IDENT_CURRENT('RequirementPipelineTxn')
		END

		SELECT @PipeLinedRequirementID
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

