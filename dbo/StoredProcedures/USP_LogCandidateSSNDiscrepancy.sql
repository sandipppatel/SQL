CREATE PROCEDURE [USP_LogCandidateSSNDiscrepancy]
 -- =============================================  
 -- Author  : Brijesh Dixit
 -- Create date : 25-02-2025
 -- Description : Insert log for candidate ssn 
    @CandidateID INT,
    @PreviousSSN NVARCHAR(250),
    @NewSSN NVARCHAR(250),
    @EntryStage VARCHAR(50),
    @CreatedBy INT
AS
BEGIN
 BEGIN TRY  
	SET NOCOUNT ON;  
	
    INSERT INTO CandidateSSNDiscrepancy (CandidateID, PreviousSSN, NewSSN, EntryStage, CreatedBy)
    VALUES (@CandidateID, @PreviousSSN, @NewSSN, @EntryStage, @CreatedBy);
	END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

