
CREATE PROCEDURE[Usp_SC_LinkedServer_External_GetAll_RequirementOrder_LocationCount]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 23 NOV 2023
-- Description	:	Get all category with count for Candidate Search jobs
-- EXEC Usp_SC_LinkedServer_External_GetAll_RequirementOrder_LocationCount  NULL,'United States',null, null,null,0
@Keywords NVARCHAR(500) = '""'
,@CountryName VARCHAR(150)=NULL
,@CityIDs VARCHAR(2000) = NULL
,@StateIDs VARCHAR(2000) = NULL
,@ZipCodeIds AS NVARCHAR(2000) = NULL
,@ClientID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
	    
		 
		DECLARE @Min INT=0
		DECLARE @Max INT=0

		SELECT @Min=MIN(LinkedServerID),@Max=MAX(LinkedServerID) FROM LinkedServerMaster WITH(NOLOCK)
		
		CREATE TABLE #BasicTemp(TitleText VARCHAR(150),[Count] INT,LabelValue VARCHAR(150));   

		WHILE (@Min<=@Max)
			BEGIN
		
				DECLARE @LinkedServerName VARCHAR(100)
					,@DatabaseName VARCHAR(100)
					,@IsLinkedServer BIT=0
					,@IsActive BIT=0
					,@IsLinked BIT=0
				SELECT  @LinkedServerName=LinkedServerName
					,@DatabaseName=DatabaseName
					,@IsLinkedServer=IsLinkedServer
					,@IsActive=IsActive
				FROM LinkedServerMaster WITH(NOLOCK)
				WHERE LinkedServerID=@Min					
				DECLARE @query NVARCHAR(MAX);
		
				DECLARE @Result INT=0	
				DECLARE @StoredProcedureName VARCHAR(150)='Usp_SC_LinkedServer_GetAll_RequirementOrder_Location'

				IF(@IsActive=1)
					BEGIN
						DECLARE @SqlQuery NVARCHAR(MAX) = 'IF EXISTS (
								SELECT 1
								FROM [' + @LinkedServerName + '].['+@DatabaseName+'].sys.procedures
								WHERE name = ''' + @StoredProcedureName + '''
							)
							SET @Result = 1
							ELSE
							SET @Result = 0'	
						-- Execute the dynamic query using sp_executesql
						EXEC sp_executesql @SqlQuery, N'@Result INT OUTPUT', @Result OUTPUT

						IF(@IsLinkedServer=1 AND @Result=1)
							BEGIN
								IF EXISTS (SELECT 1 FROM sys.servers WHERE name = @LinkedServerName AND is_linked = 1)
									BEGIN
										SET @IsLinked=1
									END	
						
								IF(@IsLinked=1)
									BEGIN
										SET @query = '
											EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_RequirementOrder_Location 
												 @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL')+',
												 @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL')+',
												 @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL')+',
												 @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL')+',										
												 @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL')+',
												 @ClientID = '+ CAST(@ClientID AS NVARCHAR(20))
										print @query
										INSERT INTO #BasicTemp(TitleText
											,[Count]
											,LabelValue)
										EXEC sp_executesql @query;
									END
							END
						ELSE
							BEGIN
								IF(@Result=1)
									BEGIN
										SET @query = '
													EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_RequirementOrder_Location 
														 @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL')+',
														 @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL')+',
														 @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL')+',
														 @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL')+',										
														 @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL')+',
														 @ClientID = '+ CAST(@ClientID AS NVARCHAR(20))
										print @query
										INSERT INTO #BasicTemp(TitleText
											,[Count]
											,LabelValue)
										EXEC sp_executesql @query;
									END
							END
					END

				SET @Min=@Min+1
			END
			SELECT TitleText AS Label,sum([Count]) as [Count],LabelValue 
			FROM #BasicTemp
			Group By TitleText,LabelValue
			ORDER BY sum([Count]) DESC
			DROP Table #BasicTemp
	SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

