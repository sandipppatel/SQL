
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_Requirement_List] 
/*
	Author		:	Haresh 
	Created date:	15-10-2015
	Description	:	Requirement Sub Client...
 	Parameters	:	EXEC	 [dbo].[usp_Requirement_List] 
							@RequirementID  = 115225 ,
							@SubClientIDs =  NULL 
*/
(
	@Flag int=null, 
	@RequirementIDs varchar(2000) = NULL,
	@AccountType int=NULL
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	If(@Flag=1)
	BEGIN
		DECLARE @tbl AS TABLE
        (
          RowID INT,
          TempID INT
        )

			INSERT INTO @tbl
			SELECT *
			FROM DelimitedSplit8K(@RequirementIDs, ',')

			delete from @tbl where TempID=0
			
			Select RM.RequirementID,RM.RequirementCode +' - '+ CM.ClientName as RequirementCode from RequirementMaster RM with (nolock)
				inner join ClientMaster CM with (nolock) on cm.clientId=RM.clientID
				--and cm.ClientAccountTypeID=@AccountType
				inner join @tbl t  on t.TempID=RM.RequirementID
    END
	ELSE IF(@Flag=2)
		BEGIN
			Select RM.RequirementID,RM.RequirementCode +' - '+ CM.ClientName as RequirementCode from RequirementMaster RM with (nolock)
				inner join ClientMaster CM with (nolock) on cm.clientId=RM.clientID
				and CM.ClientAccountTypeID=@AccountType
				where RM.RequirementID in(select RequirementID from RequirementStatusTxn where StatusID=1)
		END

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

