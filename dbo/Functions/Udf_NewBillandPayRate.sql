

CREATE FUNCTION [dbo].[Udf_NewBillandPayRate]
-- =============================================
-- Author:		Sandip Patel
-- Create date: 05-04-2021
-- Description: User Performance Goal Calculation for Indidviual User
-- =============================================
(@PayRateTypeID INT, @Rt decimal(5,2) , @ContractTypeID INT)
RETURNS DECIMAL(8,2)
AS
     BEGIN
         
         DECLARE @Rate DECIMAL(8,2) = 0.0; 

 			Select @Rate = CASE WHEN @PayRateTypeID=5 THEN 
				 CASE WHEN @ContractTypeID=7 THEN --permenant 
					@Rt
				 ELSE
					@Rt/1896 
				END
			WHEN @PayRateTypeID=4 THEN  @Rt/158
			WHEN  @PayRateTypeID=3 THEN  @Rt/79
			WHEN  @PayRateTypeID=2 THEN  @Rt/39.50
			ELSE @Rt
			END
            
      
         RETURN @Rate;
     END;

GO

