CREATE PROCEDURE [Usp_IU_SetPortalJobSearchPriority]

-- =============================================  
-- Author:  Vaibhavi Raval  
-- Create date: 02 July 2019  
-- Description: To update priority for portal search   
-- =============================================  
-- Add the parameters for the stored procedure here  
@RequirementID INT = 0,
@PriorityID INT = 1,
@IsSearchPriority BIT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from  
	-- interfering with SELECT statements.  
	SET NOCOUNT ON;

	-- Insert statements for procedure here  
	BEGIN TRY
		IF EXISTS (SELECT
					1
				FROM RequirementPriorityTxn WITH (NOLOCK)
				WHERE RequirementID = @RequirementID)
		BEGIN
			IF (SELECT
						IsSearchPriority
					FROM RequirementPriorityTxn WITH (NOLOCK)
					WHERE RequirementID = @RequirementID)
				= 1
				AND @IsSearchPriority = 0
			BEGIN
				UPDATE RequirementPriorityTxn
				SET IsSearchPriority = 0
				WHERE RequirementID = @RequirementID;
			END;
			ELSE
			IF (SELECT
						IsSearchPriority
					FROM RequirementPriorityTxn WITH (NOLOCK)
					WHERE RequirementID = @RequirementID)
				= 0
				AND @IsSearchPriority = 1
			BEGIN
				UPDATE RequirementPriorityTxn
				SET IsSearchPriority = 1
				WHERE RequirementID = @RequirementID;
			END;
		END;
		ELSE
		BEGIN
			INSERT INTO RequirementPriorityTxn (RequirementID, PriorityID, IsSearchPriority)
				VALUES (@RequirementID, @PriorityID, @IsSearchPriority);
		END;
		SELECT
			1 AS SUCCESS;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
		SELECT
			0 AS SUCCESS;
	END CATCH;
END;

GO

