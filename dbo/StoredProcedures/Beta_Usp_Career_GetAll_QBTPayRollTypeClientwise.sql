
CREATE PROCEDURE [Beta_Usp_Career_GetAll_QBTPayRollTypeClientwise]
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 21-July-2020
-- Description	: Get All Record of dbo.QBTPayRollTypeMaster
--Parameters	: Exec [usp_GetAll_QBTPayRollTypeClientwise] 
-- =============================================
	@ClientID INT = 1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;			

		IF(EXISTS (Select 1 FROM ClientPayrollConfig WHERE ClientID = @ClientID))
			BEGIN						
				SELECT QBT.QBTPayRollTypeID
					, QBT.QBTPayRollTypeText
					,COUNT(0) over() AS TotalCount 
				FROM ClientPayrollConfig CPC WITH(NOLOCK) 
				Inner Join QBTPayRollTypeMaster QBT  WITH(NOLOCK) ON QBT.QBTPayRollTypeID = CPC.QBTPayrollTypeID
				WHERE CPC.ClientID = @ClientID
			END
		ELSE
			BEGIN
				SELECT QBTPayRollTypeID
						,QBTPayRollTypeText
						,COUNT(0) over() AS TotalCount  
				FROM QBTPayRollTypeMaster WITH(NOLOCK)
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

