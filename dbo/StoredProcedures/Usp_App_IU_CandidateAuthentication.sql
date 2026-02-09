-- =============================================
-- Author: Sudhir Chovatia
-- Create date: 11 Feb 2021
-- Description: To Save Candidate Authentication 
-- parameters:  Exec [dbo].[Usp_App_IU_CandidateAuthentication]
-- =============================================
CREATE PROCEDURE [Usp_App_IU_CandidateAuthentication]
-- Add the parameters for the stored procedure here
-- @CandidateAuthenticationID INT = 0,
@CandidateID               INT = 0,
@AuthToken                 VARCHAR(1024) = NULL,
@Email                     VARCHAR(255) = NULL,
@FirstName                 VARCHAR(255) = NULL,
@Lastname                  VARCHAR(255) = NULL,
@IsActive                  BIT = 1,
@IsOutput                  BIT = 1 -- If you need don't need output then set 0

AS
BEGIN
    BEGIN TRY		
		SET NOCOUNT ON;

        IF @CandidateID = 0 OR @CandidateID = NULL
        BEGIN
            SELECT *FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
            RETURN;
        END
        ELSE IF @AuthToken = '' OR @AuthToken = NULL
        BEGIN
            SELECT *FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
            RETURN;
        END
        ELSE IF @Email = '' OR @Email = NULL
        BEGIN
            SELECT *FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
            RETURN;
        END


   
		BEGIN TRANSACTION


        IF NOT EXISTS(SELECT 1 FROM CandidateAuthentication CA WHERE CA.AuthToken = @AuthToken AND CA.Email = @Email)	
        BEGIN            
            INSERT INTO [dbo].[CandidateAuthentication]
            ( 
             CandidateID,
             AuthToken,
             Email,
             FirstName,
             LastName,
             IsActive
            )
            VALUES
            ( 
             @CandidateID,
             @AuthToken,
             @Email,
             @FirstName,
             @LastName,
             @IsActive
            )           
        END
		COMMIT TRANSACTION
		
		IF @IsOutput = 1
        BEGIN            
            SELECT 
            1 AS Status,
            CA.CandidateAuthenticationID,
            CA.CandidateID,
            CA.AuthToken,
            CA.Email,
            CA.FirstName,
            CA.LastName,
            CA.IsActive
            FROM CandidateAuthentication CA WHERE CA.AuthToken = @AuthToken AND CA.Email = @Email    
        END
	END TRY
	
	BEGIN CATCH
		Rollback Transaction 
		EXEC dbo.uspErrorHandling;
        IF @IsOutput = 1
        BEGIN
            SELECT *FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
        END        
	END CATCH
END

GO

