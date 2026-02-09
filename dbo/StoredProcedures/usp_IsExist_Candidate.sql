CREATE PROCEDURE [dbo].[usp_IsExist_Candidate]   
/*  
Author		:	Nikita  
Created ON.	:	13/1/2016  
Description :	check whether candidate exist for same email or phone number other than provided candidateid  
Parameter	:	exec [usp_IsExist_Candidate] @CandidateID=1 --always provide either phone or email  
			    exec [usp_IsExist_Candidate] @Email=N'chowsonya@yahoo.com'  
				exec [usp_IsExist_Candidate]'7327546142',Null,870090  
				exec [usp_IsExist_Candidate] '','',0  
				exec [usp_IsExist_Candidate] 'amit2_14may25@yopmail.com', '217-225-8888'   
                exec [usp_IsExist_Candidate] @Email='amit1_20may25@yopmail.com', @Phone='2171488787' ,@CompanyID = '1' 
*/  
--DECLARE  
    @Phone VARCHAR(15) = NULL, 
    @Email VARCHAR(255) = NULL, 
    @CandidateID INT = NULL, 
    @CompanyID INT = NULL 
AS 
BEGIN 
    BEGIN TRY 
        SET NOCOUNT ON; 
        SELECT TOP 1 CandidateID 
        FROM CandidateMaster WITH (NOLOCK) 
        WHERE CompanyID = @CompanyID 
          AND ( 
                (Email = @Email AND @Email IS NOT NULL AND @Email <> '') 
                OR (Mobile = @Phone AND @Phone IS NOT NULL AND @Phone <> '') 
                OR (Home = @Phone AND @Phone IS NOT NULL AND @Phone <> '') 
              ) 
          AND (@CandidateID IS NULL OR CandidateID <> @CandidateID); 
    END TRY 
    BEGIN CATCH 
        EXEC uspErrorHandling; 
    END CATCH; 
END

GO

