
CREATE PROCEDURE [Beta_usp_IU_CandidateSalary]
-- =============================================
-- Author		: Nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update Candidate Salary
-- Parameters	: Exec [usp_IU_CandidateSalary] 30000.00,40000.00,0,5,1
-- =============================================
-- Add the parameters for the stored procedure here		
       @MinSalary NUMERIC(18,2)=0
	  ,@MaxSalary NUMERIC(18,2)=0
	  ,@IsNegotiable BIT=false
	  ,@PayRateTypeID INT=0
	  ,@CandidateID INT =0
	  ,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	IF(@PayRateTypeID!=0)OR (@IsNegotiable=1)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateSalary] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
					INSERT INTO [dbo].[CandidateSalary]
						( 
						MinSalary
						,MaxSalary
						,IsNegotiable
						,PayRateTypeID
						,CandidateID
						,CompanyID
						)  
					VALUES 
						(        
						 @MinSalary
						,@MaxSalary
						,@IsNegotiable
						,@PayRateTypeID
						,@CandidateID
						,@CompanyID
						) 
				END
			ELSE
				BEGIN
					UPDATE  [dbo].[CandidateSalary] 
					 SET 
						 MinSalary=@MinSalary
						,MaxSalary=@MaxSalary
						,IsNegotiable=@IsNegotiable
						,PayRateTypeID=@PayRateTypeID
						,CompanyID=@CompanyID
					 WHERE CandidateID=@CandidateID
				END
		END
	ELSE
		BEGIN
			DELETE [dbo].[CandidateSalary]
				WHERE CandidateID=@CandidateID
		END	
	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

