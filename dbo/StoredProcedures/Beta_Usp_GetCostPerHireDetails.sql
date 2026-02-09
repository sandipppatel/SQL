
CREATE PROCEDURE [Beta_Usp_GetCostPerHireDetails]

/*
	Author		:	Shailesh Desai
	Created date:	14-APRIL-2020
	Description :	Get All Corona Communication For Rangam Cares.....
 	Parameters	:	Exec [Beta_Usp_GetCostPerHireDetails] 2
	
*/

--Declare
@CostPerHireID INT = 0
,@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 

				Select CostPerHireID						
						,Year
						,PeriodTypeID
						,Amount
						,Comment
						,CPH.CostPerHireTypeID
						,CPH.CostTypeID	
						,CPH.Month				
				from CostPerHireConfig CPH WITH(NOLOCK)				
				WHERE CPH.CostPerHireID = @CostPerHireID AND CPH.CompanyID=@CompanyID            

            
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

