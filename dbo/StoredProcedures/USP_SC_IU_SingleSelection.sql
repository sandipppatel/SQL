
CREATE PROCEDURE [USP_SC_IU_SingleSelection]
	/*
Author		: Sunil Patel
Created On	: 20th May 2022
Description	: To insert records in single selection table.
Parameters	: EXEC  [dbo].[USP_SC_IU_SingleSelection]
*/
@ActionID INT = 1		
,@SelectionID int = 0
,@CompanyID INT = 0	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON	

			IF(NOT EXISTS (SELECT 1 FROM [dbo].SingleSelection with(nolock) Where SelectionID = @SelectionID)) 
				BEGIN
					INSERT INTO [dbo].[SingleSelection]
					(						
						SelectionID,
						ActionID,
						CompanyID 
					)
					VALUES
					(						
						@SelectionID,
						@ActionID,
						@CompanyID
					)
					--SET @ID = IDENT_CURRENT('SingleSelection')
				END	
			ELSE
				BEGIN
					UPDATE [dbo].[SingleSelection]
						SET SelectionID = @SelectionID,
							ActionID = @ActionID							
						WHERE SelectionID = @SelectionID
					--SET @ID = @SelectionID
				END		

				--TODO
			  --IF(@ActionID in (3, 4, 5, 7))
     --            BEGIN
     --                EXEC [dbo].[Usp_RTN_IU_CloudNotificationForCandidateStatus]
     --                     @SelectionID, @ActionID;
     --            END;
			  
			  								
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

