
CREATE PROCEDURE [Beta_Usp_GetSalaryMasterDetails]

/*
	Author		:	Shailesh Desai
	Created date:	01-May-2020
	Description :	Get Salary Master
 	Parameters	:	Exec [Beta_Usp_GetSalaryMasterDetails] 2
	
*/

--Declare
@SalaryID INT = 0
,@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 

				Select SalaryID	
						,RoleID					
						,Year						
						,Amount										
				from RoleWiseSalaryMaster CPH WITH(NOLOCK)				
				WHERE CPH.SalaryID = @SalaryID AND CPH.CompanyID = @CompanyID            

            
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

