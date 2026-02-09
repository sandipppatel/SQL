CREATE PROCEDURE [usp_IU_EmploymentRate]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 08-01-2016
-- Description	: Insert/update EmploymentRate
-- Parameters	: Exec [usp_IU_EmploymentRate] 
-- Select * from EmploymentRate
-- =============================================
 
-- Parameters for EmploymentRate Table
 @EmploymentOATXNID	int =0 
,@EmploymentRateID int = 0 
,@IsExempt bit =0
,@ExemptBillRateFromClient numeric(9,2) =0
,@ExemptPayRateToCandidate numeric(9,2)=0
,@ExemptOverTimeRate numeric(9,2)=0
,@PayRateTypeID int = 0
,@EffectiveStartDate datetime = getdate
,@EffectiveEndDate datetime = getdate
 
	
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
 
				/* ----- Insert into dbo.EmploymentRate  Table    ---- */
			if(not exists (Select 1 From dbo.EmploymentRate Where EmploymentRateID = @EmploymentRateID)) 
				Begin   ------------  Insert 
								INSERT INTO [dbo].[EmploymentRate]
									   ([EmploymentOATXNID]
									   ,[IsExempt]
									   ,[ExemptBillRateFromClient]
									   ,[ExemptPayRateToCandidate]
									   ,[ExemptOverTimeRate]
									   ,[PayRateTypeID]
									   ,[EffectiveStartDate]
									   ,[EffectiveEndDate])
								 VALUES
									   (@EmploymentOATXNID 
									   ,@IsExempt 
									   ,@ExemptBillRateFromClient 
									   ,@ExemptPayRateToCandidate 
									   ,@ExemptOverTimeRate 
									   ,@PayRateTypeID 
									   ,@EffectiveStartDate 
									   ,@EffectiveEndDate )
				END
			ELSE
				BEGIN
							UPDATE [dbo].[EmploymentRate]
							   SET [IsExempt] = @IsExempt 
								  ,[ExemptBillRateFromClient] = @ExemptBillRateFromClient 
								  ,[ExemptPayRateToCandidate] = @ExemptPayRateToCandidate 
								  ,[ExemptOverTimeRate] = @ExemptOverTimeRate 
								  ,[PayRateTypeID] = @PayRateTypeID 
								  ,[EffectiveStartDate] = @EffectiveStartDate 
								  ,[EffectiveEndDate] = @EffectiveEndDate 
								  ,[EmploymentOATXNID] = @EmploymentOATXNID 
							 WHERE EmploymentRateID=@EmploymentRateID

				END	
			exec Usp_GetAll_EmploymentRateByOATXN @EmploymentOATXNID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

