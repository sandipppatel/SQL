CREATE PROCEDURE [Beta_Usp_GetAllCostPerHireConfig]

/*
	Author		:	Shailesh Desai
	Created date:	14-APRIL-2020
	Description :	Get All Corona Communication For Rangam Cares.....
 	Parameters	:	Exec [Beta_Usp_GetAllCostPerHireConfig] 2,0,1
	
*/

--Declare
@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON; 

				Select CostPerHireID
						,CPH.CostPerHireTypeID
						,Year
						,PTM.PeriodTypeID
						,Amount
						,Comment
						,CreatedBy
						,CPH.CreatedDate
						,PTM.PeriodTypeText AS PeriodType
						,UM.DisplayUserName AS UserName
						,CHT.CostPerHireTypeText,
						--,CASE WHEN CHT.CostTypeID = 1 THEN 'Fixed' ELSE 'Variable' END AS 
						CTM.CostType
				from CostPerHireConfig CPH WITH(NOLOCK)
				INNER JOIN CostPerHireType CHT WITH(NOLOCK) ON CHT.CostPerHireTypeID = CPH.CostPerHireTypeID
				INNER JOIN PeriodTypeMaster PTM WITH(NOLOCK) ON PTM.PeriodTypeID = CPH.PeriodTypeID
				INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = CPH.CreatedBy
				INNER JOIN CostTypeMaster CTM WITH(NOLOCK) ON CTM.CostTypeID= CPH.CostTypeID
				and CTM.CostTypeID = CHT.CostTypeID
				WHERE CPH.CompanyID=@CompanyID            

            
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

