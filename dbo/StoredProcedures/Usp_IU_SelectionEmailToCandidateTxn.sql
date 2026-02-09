

CREATE PROCEDURE [dbo].[Usp_IU_SelectionEmailToCandidateTxn]
--=============================================
--	Author		: Aravindhan
--	Created On	: 02-Dec-2022
--	Description	: [Usp_IU_Selection
--	Parameters	: EXEC  [dbo].[Usp_IU_SelectionEmailToCandidateTxn] 1,2,4,21380
--=============================================
	@EmailToCandidateID int = 0
	,@SelectionID INT = 0	
	,@CRAStatus INT = 0
AS
BEGIN
	BEGIN TRY
	
		SET NOCOUNT ON
		DECLARE @ID INT
		
					IF(NOT EXISTS (SELECT 1 FROM [dbo].SelectionEmailToCandidateTxn WITH(NOLOCK) WHERE SelectionID = @SelectionID))
						BEGIN

						INSERT INTO [dbo].[SelectionEmailToCandidateTxn]
					   ([EmailToCandidateID]
					   ,[SelectionID]
					   ,[CRAStatus]
					   ,CreatedDate)
						 VALUES
					   (@EmailToCandidateID
					   ,@SelectionID
					   ,@CRAStatus
					   ,GETDATE())							
							SET @ID = IDENT_CURRENT('SelectionEmailToCandidateTxn')
						END
				ELSE
				BEGIN										
					UPDATE [dbo].[SelectionEmailToCandidateTxn]
					SET [EmailToCandidateID] = @EmailToCandidateID,
						[CRAStatus] = 	@CRAStatus				
					WHERE 	SelectionID = @SelectionID		
																	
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

