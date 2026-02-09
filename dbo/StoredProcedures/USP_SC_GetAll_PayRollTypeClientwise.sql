


CREATE PROCEDURE [USP_SC_GetAll_PayRollTypeClientwise]
-- =============================================
-- Author		: SUNIL PATEL
-- Create date	: 29th Nov 2022
-- Description	: Get All Record of dbo.QBTPayRollTypeMaster
--Parameters	: Exec [USP_SC_GetAll_PayRollTypeClientwise] 5
-- =============================================
	@ClientID INT = 1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;			

		IF(EXISTS (Select 1 FROM ClientPayrollConfig WHERE ClientID = @ClientID))
			BEGIN						
				SELECT QBT.QBTPayRollTypeID AS PayRollTypeID
					, QBT.QBTPayRollTypeText  AS PayRollTypeText
					--,COUNT(0) over() AS TotalCount 
				FROM ClientPayrollConfig CPC WITH(NOLOCK) 
				Inner Join QBTPayRollTypeMaster QBT  WITH(NOLOCK) ON QBT.QBTPayRollTypeID = CPC.QBTPayrollTypeID
				WHERE CPC.ClientID = @ClientID
			END
		ELSE
			BEGIN
				SELECT QBTPayRollTypeID  AS PayRollTypeID
						,QBTPayRollTypeText AS PayRollTypeText
						--,COUNT(0) over() AS TotalCount  
				FROM QBTPayRollTypeMaster WITH(NOLOCK)
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

