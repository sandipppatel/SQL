

CREATE PROCEDURE [Beta_usp_Get_User_Menu_Xml]
	@UserID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF OBJECT_ID('tempdb..#Permit') IS NOT NULL
			BEGIN
				DROP TABLE #Permit
			END
		IF OBJECT_ID('tempdb..#Temp') IS NOT NULL
			BEGIN
				DROP TABLE #Temp
			END 
		 select
			distinct mi.MenuID, mi.MenuTitle, subparent.MenuTitle as subparent, parent.MenuTitle as parent
			,per.PermissionDescription,per.PermissionID
		into #Temp from
			Permission per 
			left join MenuMaster mi WITH(NOLOCK) on (per.MenuID= mi.MenuID)
			left join MenuMaster subparent WITH(NOLOCK) on (subparent .MenuID= mi.ParentID)
			left join MenuMaster parent WITH(NOLOCK) on (parent.MenuID= subparent .ParentID)
		WHERE PermissionID in 
							( SELECT PermissionID FROM UserPermission WITH(NOLOCK) WHERE userID=@UserID 
								UNION
							SELECT PermissionID FROM RolePermission WITH(NOLOCK) WHERE  RoleID 
								IN(SELECT RoleID FROM UserRoles WITH(NOLOCK) WHERE userID=@UserID) 
							) 

		SELECT  PermissionID,
		Substring(PermissionDescription, 1,Charindex('-', PermissionDescription)-1) as ControllerName
		,Substring(PermissionDescription, Charindex('-', PermissionDescription)+1, LEN(PermissionDescription)) as  ActionName
		,menutitle
		,subparent
		,parent
	  into #Permit FROM #Temp

	update #Permit set parent=subparent,subparent=MenuTitle where parent is null 
  
    select parent as '@Name'    
	,isnull((SELECT  
					subparent as '@Name'

					,isnull((SELECT  
					ControllerName as '@Name' 

					,isnull((SELECT  
							ActionName 
						FROM #Permit AN
						WHERE AN.ControllerName=CN.ControllerName
						--and an.subparent is not null
						group by ActionName
						FOR XML PATH(''), TYPE
						),'')


				FROM #Permit cn
				WHERE cn.subparent=submenu.subparent
				--and an.subparent is not null
				group by ControllerName
				FOR XML PATH('ControllerName'), TYPE
				),'')


				FROM #Permit submenu
				WHERE submenu.parent=PT.parent	
				--and an.subparent is not null
				group by subparent
				FOR XML PATH('SubMenu'), TYPE
				),'')
		from #Permit PT
			where parent is not null
		 group by parent 
		 FOR XML PATH('Menu'), ROOT('TreeView')

		 drop table #Permit
		drop table #Temp

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

