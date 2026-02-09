


CREATE PROCEDURE [Usp_IU_SingleSelection]
	/*
Author		: Nehal
Created On	: 01/06/2015
Description	: [Usp_IU_SingleSelection]
Parameters	:
			EXEC  [dbo].[Usp_IU_SingleSelection]
				//Will provide you param soon		
*/
	@ActionID INT = 1		
	,@SelectionID int = 0	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		--DECLARE @ID INT

			IF(NOT EXISTS (SELECT 1 FROM [dbo].SingleSelection with(nolock) Where SelectionID = @SelectionID)) 
				BEGIN
					INSERT INTO [dbo].[SingleSelection]
					(						
						SelectionID,
						ActionID
					)
					VALUES
					(						
						@SelectionID,
						@ActionID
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
			  
			  IF(@ActionID in (3, 4, 5, 7))
                 BEGIN
                     EXEC [dbo].[Usp_RTN_IU_CloudNotificationForCandidateStatus]
                          @SelectionID, @ActionID;
                 END;
			  				
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

