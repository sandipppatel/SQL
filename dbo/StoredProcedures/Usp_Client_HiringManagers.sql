



CREATE PROCEDURE [Usp_Client_HiringManagers]
	/*
Author		: nikita
Created On	: 29/09/2015
Description	: Client Usp_Client_HiringManagers...............
Parameters	:
			EXEC  [dbo].[Usp_Client_HiringManagers]
				@PageNo = 1,
				@PageSize = 50,
				@ClientID=115		
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ClientID int =null
	,@SearchString VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT
		
		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		SELECT	chm.ClientHiringManagerID
				,CHM.ClientHiringManagerName
				,CHM.ClientID
				,CHM.DepartmentID
				,CHM.Title
				,CHM.Email
				,Phone=stuff(stuff(CHM.Phone, 4, 0, '-'), 8, 0, '-')
				,Fax=stuff(stuff(CHM.Fax, 4, 0, '-'), 8, 0, '-')
				,CHM.Extension
				,CA.AddressID
				,Location=CA.Address1
				,CA.ZIPCode	
				,CA.ZIPCodeID
				,MainLocation=concat(nullif(CA.CityName,''),+ ',' + CA.StateShortName)
				,CHM.CreatedBy
				,CHM.CreatedDate
				,CHM.ModifiedBy
				,CHM.ModifiedDate
			    ,dm.DepartmentName
				,CHM.IsActive
			    ,COUNT(chm.ClientHiringManagerID) over() AS TotalCount
		 from ClientHiringManagerMaster	chm with (nolock)
		 left outer join DepartmentMaster dm with (nolock) on dm.DepartmentID=chm.DepartmentID
		 left outer join ClientHiringManagerContactTxn chmCT with (nolock) on chmCT.ClientHiringManagerID =chm.ClientHiringManagerID
		 LEFT OUTER JOIN vw_AddressDetail CA  WITH (NOLOCK) ON CA.AddressID= chmCT.AddressID
		where chm.ClientID=@ClientID	
				AND  (((@SearchString <> '' AND @SearchString IS NOT NULL)
                                         AND ClientHiringManagerName LIKE '%' + @SearchString + '%' 
                           )OR ((@SearchString IS NULL OR  @SearchString = '' )						
                                         AND (1 = 1))
						)
				--AND chm.IsActive = 1

		ORDER BY chm.ClientHiringManagerName ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

