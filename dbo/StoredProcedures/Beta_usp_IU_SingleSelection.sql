

CREATE PROCEDURE [Beta_usp_IU_SingleSelection]
	/*
Author		: Haresh Kyada
Created On	: 11/12/2018
Description	: [Beta_usp_IU_SingleSelection]
Parameters	:EXEC  [dbo].[Beta_usp_IU_SingleSelection]
			
*/
@ActionID INT = 1		
,@SelectionID INT = 0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		--DECLARE @ID INT

			IF(NOT EXISTS (SELECT 1 FROM [dbo].SingleSelection WITH(NOLOCK) WHERE SelectionID = @SelectionID
			AND CompanyID=@CompanyID)) 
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
						AND CompanyID=@CompanyID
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

