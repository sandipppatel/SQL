CREATE VIEW [dbo].[VW_StateWiseHiredSummary]
AS
SELECT Country, [State], ISNULL([2020],0) [2020], ISNULL([2021],0) [2021], ISNULL([2022],0) [2022], ISNULL([2023],0) [2023]
FROM 
(
SELECT year(EmploymentStartDate) [Year], CountryName as Country, [State], Count(1) [TotalCount] 
FROM [dbo].[Beta_Vw_TotalHiredCandidateList] WITH(NOLOCK) 
	WHERE   year(EmploymentStartDate) >= 2020
	Group by year(EmploymentStartDate), CountryName, [State]  having CountryName  = 'United States'
	--Order by  year(EmploymentStartDate)
)
as ss Pivot
(
max(TotalCount) for [Year] in([2020], [2021], [2022], [2023])
) as zz

GO

