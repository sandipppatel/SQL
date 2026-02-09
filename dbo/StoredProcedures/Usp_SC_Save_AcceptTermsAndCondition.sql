CREATE PROCEDURE [dbo].[Usp_SC_Save_AcceptTermsAndCondition]     
-- =============================================    
-- Author:  Aravindhan. R  
-- Create date: 29-Jul-2024    
-- Description: Save Terms And Condition    
-- EXEC command : Exec [Usp_SC_Save_AcceptTermsAndCondition] 'test@rangam.com',1  
-- Changes History
-- SrNo     UpdatedON      UpdatedBy          DESC
-- 1        10-Oct-2025     Sandip Patel      It is created due SP is not existed and error found to Dynatrace SQL Exeception Logging 
--                                              -> Could not find stored procedure 'Usp_SC_Save_AcceptTermsAndCondition'  
-- =============================================    
@UserEmail   VARCHAR(250),    
@IsAcceptTermAndCondition   BIT = 0     
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;                                    
                     UPDATE CandidateAppVerification    
                       SET    
                           IsAcceptTermAndCondition = @IsAcceptTermAndCondition,    
                           VerificationDate = GETDATE()    
                     WHERE EmailCode = @UserEmail;    
                                                           
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH       
             EXEC uspErrorHandling;        
   RETURN;    
         END CATCH;    
    SELECT 1   
     END;

GO

