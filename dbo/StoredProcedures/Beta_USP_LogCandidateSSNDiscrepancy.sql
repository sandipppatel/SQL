CREATE PROCEDURE [Beta_USP_LogCandidateSSNDiscrepancy]
 -- =============================================  
 -- Author  : Brijesh Dixit
 -- Create date : 25-02-2025
 -- Description : Insert log for candidate ssn 
	@CandidateID INT = 0,    
	@PreviousSSN NVARCHAR(250) = NULL,  -- Encrypted previous SSN    
	@NewSSN NVARCHAR(250) = NULL,  -- Encrypted new SSN    
	@EntryStage VARCHAR(50) = NULL,    
	@CreatedBy INT = 1,  
	@SelectionID INT = 0   
AS
BEGIN
 BEGIN TRY  
	SET NOCOUNT ON;  
	 -- Decrypt SSNs for comparison  
        DECLARE @DecryptedPrevSSN NVARCHAR(25), @DecryptedNewSSN NVARCHAR(25);  
        SET @DecryptedPrevSSN = DBO.AESDecrypt(@PreviousSSN);  
        SET @DecryptedNewSSN = DBO.AESDecrypt(@NewSSN);  
  
        -- Remove special characters (like '-') for clean comparison  
        DECLARE @CleanPrevSSN NVARCHAR(25), @CleanNewSSN NVARCHAR(25);  
        SET @CleanPrevSSN = LOWER(REPLACE(@DecryptedPrevSSN, '-', ''));  
        SET @CleanNewSSN = LOWER(REPLACE(@DecryptedNewSSN, '-', ''));  
  
        -- Get length of PreviousSSN (for dynamic comparison)  
        DECLARE @PrevSSNLength INT = LEN(@CleanPrevSSN);  
        DECLARE @NewSSNSubstring NVARCHAR(25) = RIGHT(@CleanNewSSN, @PrevSSNLength);  
  
        -- Determine Matching Status  
        DECLARE @Status VARCHAR(50) = CASE   
            WHEN @CleanNewSSN LIKE '%' + @CleanPrevSSN + '%' THEN 'Resolved' -- If NewSSN contains PreviousSSN  
            WHEN @NewSSNSubstring = @CleanPrevSSN THEN 'Resolved' -- If last @PrevSSNLength characters match  
            ELSE 'Pending'   
        END;  
  
        -- Check if a discrepancy already exists  
        IF NOT EXISTS (  
            SELECT 1 FROM CandidateSSNDiscrepancy   
            WHERE CandidateID = @CandidateID   
              AND LOWER(REPLACE(DBO.AESDecrypt(PreviousSSN), '-', '')) = @CleanPrevSSN  
              AND LOWER(REPLACE(DBO.AESDecrypt(NewSSN), '-', '')) = @CleanNewSSN  
              AND EntryStage = @EntryStage  
              AND Status IN ('Pending', 'Resolved')  
        )  
        BEGIN  
            -- Insert discrepancy log  
            INSERT INTO CandidateSSNDiscrepancy (CandidateID, PreviousSSN, NewSSN, EntryStage, CreatedBy, Status, SelectionID)    
            VALUES (@CandidateID, @PreviousSSN, @NewSSN, @EntryStage, @CreatedBy, @Status, @SelectionID);   
  
            -- Send notification only if status is 'Pending'  
            IF (@Status = 'Pending' AND @SelectionID IS NOT NULL AND @SelectionID <> 0)  
            BEGIN  
                EXEC dbo.Beta_USP_SSNDiscrepancyNotification  
                    @CandidateID = @CandidateID,  
                    @PreviousSSN = @DecryptedPrevSSN,  
                    @NewSSN = @DecryptedNewSSN,  
                    @EntryStage = @EntryStage,  
                    @CreatedBy = @CreatedBy,  
                    @SelectionID = @SelectionID,  
                    @CompanyID = 1;  
            END  
        END  
	END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

