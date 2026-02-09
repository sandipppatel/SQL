CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateLoginTxn]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 09 May 2023
-- Description	: Insert Candidate Login History
-- Parameters	: EXEC [Beta_Usp_Career_IU_CandidateLoginTxn]
-- =============================================
@CandidateID  INT  = NULL,
@IPAddress NVARCHAR(50) = NULL,
@UserAgent NVARCHAR(50) = NULL,
@LoginStatus NVARCHAR(50) = NULL,
@CompanyID  INT  = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 DECLARE @ID INT
             IF(@CandidateID IS NOT NULL OR @CandidateID > 0)
                 BEGIN
						INSERT INTO CandidateLoginTxn(CandidateID
										,LoginTimeStamp
										,LogoutTimeStamp
										,IPAddress
										,UserAgent
										,LoginStatus
										,CompanyID)
						 VALUES(@CandidateID
								,GETDATE()
								,NULL
								,@IPAddress
								,@UserAgent
								,@LoginStatus
								,@CompanyID)

						SET @ID = IDENT_CURRENT('CandidateLoginTxn')
                 END;   
				 SELECT @ID          
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

