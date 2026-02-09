CREATE PROCEDURE [Beta_usp_ExecDynamicQuery]

-- =============================================
-- Author:	Haresh  Kyada
-- Create date: 06/24/2021
-- Description:	execute dynamic query
-- =============================================
@spName VARCHAR(100) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
		 
		 DECLARE @ColPK VARCHAR(2000);

		 SELECT @ColPK=CONCAT('SELECT ',Value,' AS GeneralID,',text,' AS GeneralText FROM ',spname) 
		 FROM OnboardingRequestMaster where SPName=@spName  
		 EXEC (@ColPK);

         --DECLARE @ColPK VARCHAR(200);
         --SET @ColPK =
         --(
         --    SELECT COLUMN_NAME
         --    FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
         --    WHERE OBJECTPROPERTY(OBJECT_ID(CONSTRAINT_SCHEMA+'.'+QUOTENAME(CONSTRAINT_NAME)), 'IsPrimaryKey') = 1
         --          AND TABLE_NAME = @spName
         --);
         --DECLARE @ColName VARCHAR(200)=
         --(
         --    SELECT TOP 1 c.name AS ColName
         --    FROM sys.columns c
         --         JOIN sys.tables t ON c.object_id = t.object_id
         --    WHERE(c.name LIKE '%Name%'
         --          OR c.name LIKE '%Text%')
         --         AND t.name = @spName
         --);
         ---- Insert statements for procedure here
         ----SELECT @ColPK AS Value,
         ----       @ColName AS Text;
         --DECLARE @SQL NVARCHAR(1000);
         --SET @SQL = 'SELECT '+@ColPK+' AS [GeneralID],'+@ColName+' AS [GeneralText] FROM '+@spName+';';
         --EXEC (@SQL);
     END;

GO

