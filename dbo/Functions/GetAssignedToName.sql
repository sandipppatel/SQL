CREATE FUNCTION [dbo].[GetAssignedToName]
(
	@IDs nvarchar(max)
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	DECLARE @assignedToName varchar(max)
	SET @assignedToName= ''
	SELECT @assignedToName= @assignedToName + [UserMaster].DisplayUserName + ', ' 
		FROM [UserMaster]
		WHERE [UserMaster].UserID IN (SELECT ID FROM DBO.fnStringToIntArray(@IDs))

	SET @assignedToName = RTRIM(ISNULL(@assignedToName, ''))
	
	SET @assignedToName = REVERSE(
								STUFF(
									REVERSE(LTRIM(RTRIM(@assignedToName))), 
									1, 
									CASE WHEN SUBSTRING((REVERSE(LTRIM(RTRIM(@assignedToName)))), 1, 1) = ',' THEN 1 ELSE 0 END, 
									''
								)
							)
	RETURN @assignedToName
END

GO

