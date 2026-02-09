
CREATE PROCEDURE [Beta_Usp_GetCostPerHireType]

/*
	Author		:	Shailesh Desai
	Created date:	26-MAY-2020
	Description :	Get Cost Per Hire Type Details
 	Parameters	:	Exec [Beta_Usp_GetCostPerHireType] 2
	
*/

--Declare
@CostPerHireTYPEID INT = 0
,@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 

				Select CHT.CostPerHireTypeID
						,CHT.CostPerHireTypeText
						,CHT.CostTypeID
						,CHT.CompanyID
				from CostPerHireType CHT WITH(NOLOCK)				
				WHERE CHT.CostPerHireTypeID = @CostPerHireTYPEID 
				AND CHT.CompanyID=@CompanyID   
            
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

