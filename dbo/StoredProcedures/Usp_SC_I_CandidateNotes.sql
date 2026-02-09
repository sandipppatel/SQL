
CREATE PROCEDURE [Usp_SC_I_CandidateNotes]
-- =============================================
-- Author		: Aravindhan 
-- Create date	: 11-May-2022
-- Description	: Insert ClCandidateNotes 

/*
	Parameters	: Exec [Usp_SC_I_CandidateNotes]  
*/

-- =============================================
@CandidateID   INT = 0,
@Notes VARCHAR(MAX) = NULL,
@CompanyID INT = 0,
@CreatedDate DATETIME = NULL,
@UserID   INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT = 0; 			                         
                         BEGIN                            
							INSERT INTO [dbo].[CandidateNotes]
									   ([CandidateID]
									   ,[Notes]
									   ,[CompanyID]
									   ,[CreatedDate]
									   ,[CreatedBy])
								 VALUES
									   ( @CandidateID,
										 @Notes, 
										 1, 
										 GetDate(),
										 @UserID)
                             SET @ID = IDENT_CURRENT('CandidateNotes');
                         END
			 SELECT @ID      
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

