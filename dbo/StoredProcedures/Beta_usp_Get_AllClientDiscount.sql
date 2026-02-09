CREATE PROCEDURE [Beta_usp_Get_AllClientDiscount]
-- =============================================
--Author		: SWETA RANA
--Created On	: 3-12-2019
--Description	: Get All Record of dbo.ClientDiscount FOR All Client
--Parameters	: Exec [Beta_usp_Get_AllClientDiscount] 1,1,0,NULL,'ClientName',0
-- =============================================
@CompanyID TINYINT = NULL
,@PageNo INT = 1
,@PageSize INT = 0
,@SearchString VARCHAR(100) = NULL
,@OrderBy VARCHAR(50) = 'ClientName'
,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON
             SELECT [ClientID],
                    [ClientName],
				[IsActive],
                    ISNULL([Standard], 0.00) [Standard],
                    ISNULL([Volume], 0.00) [Volume],
                    ISNULL([Prompt Payment], 0.00) [PromptPayment],
                    ISNULL([VMS Tool], 0.00) [VMSTool],
				COUNT(0) over() AS TotalCount
             FROM
             (
                 SELECT CM.ClientID AS ClientID,
                        CM.ClientName,
				    CM.IsActive,
                        DTM.DiscountTypeText AS DiscountTypeText,
                        ISNULL(CAST(DiscountPercentage as float) * 100.00  , 0.00) AS DiscountPercentage
				     
                 FROM ClientMaster CM WITH(NOLOCK)
                      LEFT JOIN ClientDiscount CD WITH(NOLOCK) ON CM.ClientID = CD.ClientID
                      LEFT JOIN DiscountTypeMaster DTM WITH(NOLOCK) ON CD.DiscountTypeID = DTM.DiscountTypeID
				  WHERE CM.CompanyID=@CompanyID
             ) t PIVOT(SUM(DiscountPercentage) FOR DiscountTypeText IN([Standard],
                                                                       [Volume],
                                                                       [Prompt Payment],
                                                                       [VMS Tool])) AS pivot_table
			
			 WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ClientName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY  IsActive
				desc			
				
				
		--  Offset @firstRecord rows

		--FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

