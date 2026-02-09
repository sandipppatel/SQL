CREATE PROCEDURE [usp_IU_CandidateSalary]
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
	  --,@SalaryID INT =0
	  ,@CandidateID INT =0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	IF(@CandidateID!=0)
	BEGIN
	IF(NOT EXISTS(SELECT 1 FROM [CandidateSalary] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
		BEGIN
			IF(@PayRateTypeID!=0)OR (@IsNegotiable=1)		
				--insert
				BEGIN
					INSERT INTO [dbo].[CandidateSalary]
							( 
							  MinSalary
							 ,MaxSalary
							 ,IsNegotiable
							 ,PayRateTypeID
							 ,CandidateID
							)  
						VALUES 
							(            
							  @MinSalary
							 ,@MaxSalary
							 ,@IsNegotiable
							 ,@PayRateTypeID
							 ,@CandidateID
							) 
					
				END
		END
	--update
	ELSE
		BEGIN
			IF(@PayRateTypeID!=0) or(@IsNegotiable=1)
				BEGIN
					UPDATE  [dbo].[CandidateSalary] 
					 SET 
						 MinSalary=@MinSalary
						,MaxSalary=@MaxSalary
						,IsNegotiable=@IsNegotiable
						,PayRateTypeID=@PayRateTypeID
						--,CandidateID=@CandidateID
					 WHERE CandidateID=@CandidateID
					 
					
				END
			ELSE
				BEGIN
					DELETE [dbo].[CandidateSalary]
						 WHERE CandidateID=@CandidateID
				END
		END	
		
	END
	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

